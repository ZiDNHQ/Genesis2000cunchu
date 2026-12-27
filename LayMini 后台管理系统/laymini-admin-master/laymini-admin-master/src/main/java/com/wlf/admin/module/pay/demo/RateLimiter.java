package com.wlf.admin.module.pay.demo;

import cn.hutool.core.thread.ThreadUtil;
import lombok.extern.slf4j.Slf4j;

import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

/**
 * 执行频率控制器（令牌桶算法）
 */
@Slf4j
public class RateLimiter {
    private final int capacity;          // 桶容量（最大令牌数）
    private final Lock refillLock = new ReentrantLock();  // 补充令牌的锁
    private final AtomicInteger tokens;        // 当前令牌数
    protected long refillInterval;   // 补充令牌的时间间隔（毫秒）
    protected long lastRefillTime;         // 上次补充令牌的时间
    private int refillTokens;      // 每次补充的令牌数

    /**
     * 构造方法
     *
     * @param capacity       桶容量
     * @param refillTokens   每次补充的令牌数
     * @param refillInterval 补充间隔
     * @param unit           时间单位
     */
    public RateLimiter(int capacity, int refillTokens, long refillInterval, TimeUnit unit) {
        this.capacity = capacity;
        this.refillTokens = refillTokens;
        this.refillInterval = unit.toMillis(refillInterval);
        this.tokens = new AtomicInteger(capacity);
        this.lastRefillTime = System.currentTimeMillis();
    }

    // ------------------- 使用示例 -------------------
    public static void main(String[] args) throws InterruptedException {
        // 创建一个限流器：容量10，每秒补充5个令牌
        RateLimiter limiter = new RateLimiter(10, 5, 1, TimeUnit.SECONDS);
        // 模拟20次请求
        ThreadUtil.execAsync(() -> {
            for (int i = 0; i < 100; i++) {
                try {
//                    limiter.acquire();
//                    log.info("执行操作: {} ✅", i);
                    if (limiter.tryAcquire()) {
                        log.info("执行操作: {} ✅", i);
                    } else {
                        log.info("拒绝操作: {} ❌", i);
                    }
                } catch (Exception e) {
                    log.error(e.getMessage(), e);
                }

            }
        });

        ThreadUtil.execAsync(() -> {
            // 五秒后动态扩容
            ThreadUtil.safeSleep(5000);
            limiter.updateRate(10, 1, TimeUnit.SECONDS);
        });
    }


    public void updateRate(int newRefillTokens, long newRefillInterval, TimeUnit unit) {
        refillLock.lock();
        try {
            this.refillTokens = newRefillTokens;
            this.refillInterval = unit.toMillis(newRefillInterval);
            // 重置补充时间
            this.lastRefillTime = System.currentTimeMillis();
        } finally {
            refillLock.unlock();
        }
    }

    /**
     * 尝试执行操作（非阻塞）
     *
     * @return true-允许执行，false-拒绝执行
     */
    public boolean tryAcquire() {
        refillTokensIfNeeded();
        int current = tokens.get();
        return current > 0 && tokens.compareAndSet(current, current - 1);
    }

    /**
     * 阻塞直到获得令牌
     */
    public void acquire() throws InterruptedException {
        while (true) {
            if (tryAcquire()) {
                return;
            }
            TimeUnit.MILLISECONDS.sleep(10); // 避免CPU空转
        }
    }

    /**
     * 补充令牌（需要加锁避免并发问题）
     */
    private void refillTokensIfNeeded() {
        long now = System.currentTimeMillis();
        if (now - lastRefillTime >= refillInterval) {
            refillLock.lock();
            try {
                // 双重检查锁
                if (now - lastRefillTime >= refillInterval) {
                    int current = tokens.get();
                    int newTokens = Math.min(current + refillTokens, capacity);
                    tokens.set(newTokens);
                    lastRefillTime = now;
                }
            } finally {
                refillLock.unlock();
            }
        }
    }
}