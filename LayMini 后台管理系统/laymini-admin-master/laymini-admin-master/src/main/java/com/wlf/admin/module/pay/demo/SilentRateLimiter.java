package com.wlf.admin.module.pay.demo;

import lombok.extern.slf4j.Slf4j;

import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;
import java.util.concurrent.locks.Condition;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

@Slf4j
public class SilentRateLimiter {
    private final AtomicLong availableTokens;
    private final Lock tokenLock = new ReentrantLock();
    private final Condition tokensAvailable = tokenLock.newCondition();
    private final long refillIntervalNanos;
    private final long maxBurst;
    private volatile long nextRefillNanos;

    /**
     * 令牌桶限流器构造函数
     *
     * @param maxRequestsPerSecond 每秒最大请求数
     */
    public SilentRateLimiter(int maxRequestsPerSecond) {
        if (maxRequestsPerSecond <= 0) {
            throw new IllegalArgumentException("maxRequestsPerSecond must be greater than 0");
        }

        this.maxBurst = maxRequestsPerSecond;
        this.availableTokens = new AtomicLong(maxRequestsPerSecond);
        this.refillIntervalNanos = TimeUnit.SECONDS.toNanos(1) / maxRequestsPerSecond;
        this.nextRefillNanos = System.nanoTime() + refillIntervalNanos;

        // 令牌补充线程
        Thread refillThread = new Thread(this::refillTokenLoop, "TokenRefillThread");
        refillThread.setDaemon(true);
        refillThread.start();
    }

    public static void main(String[] args) {
        // 创建限流器（每秒最多处理3个请求）
        SilentRateLimiter rateLimiter = new SilentRateLimiter(3);

        // 示例使用1：非阻塞获取
        for (int i = 0; i < 10; i++) {
            if (rateLimiter.tryAcquire()) {
                System.out.println("执行任务: " + i + " (非阻塞)");
            } else {
                System.out.println("请求被限流: " + i);
            }
        }

        // 示例使用2：阻塞获取
        for (int i = 0; i < 10; i++) {
            rateLimiter.acquire(); // 会阻塞直到有可用令牌
            System.out.println("执行任务: " + i + " (阻塞)");
        }

        // 示例使用3：带超时的获取
        for (int i = 0; i < 10; i++) {
            if (rateLimiter.tryAcquire(500, TimeUnit.MILLISECONDS)) {
                System.out.println("执行任务: " + i + " (带超时)");
            } else {
                System.out.println("请求超时: " + i);
            }
        }

        rateLimiter.shutdown();
    }

    /**
     * 尝试获取令牌（非阻塞）
     *
     * @return true 表示获取到令牌，false 表示令牌不足
     */
    public boolean tryAcquire() {
        return tryAcquire(1);
    }

    /**
     * 尝试获取多个令牌（非阻塞）
     *
     * @param permits 需要的令牌数
     * @return true 表示获取到足够令牌，false 表示令牌不足
     */
    public boolean tryAcquire(int permits) {
        if (permits <= 0) {
            throw new IllegalArgumentException("Permits must be positive");
        }

        refillTokens();
        long currentTokens = availableTokens.get();

        if (currentTokens >= permits) {
            return availableTokens.compareAndSet(currentTokens, currentTokens - permits);
        }
        return false;
    }

    /**
     * 阻塞获取令牌
     */
    public void acquire() {
        acquire(1);
    }

    /**
     * 阻塞获取多个令牌
     *
     * @param permits 需要的令牌数
     */
    public void acquire(int permits) {
        if (permits <= 0) {
            throw new IllegalArgumentException("Permits must be positive");
        }

        tokenLock.lock();
        try {
            while (true) {
                refillTokens();
                long currentTokens = availableTokens.get();

                if (currentTokens >= permits) {
                    if (availableTokens.compareAndSet(currentTokens, currentTokens - permits)) {
                        return;
                    }
                } else {
                    // 计算等待时间（基于下次令牌刷新时间）
                    long waitNanos = nextRefillNanos - System.nanoTime();
                    if (waitNanos <= 0) {
                        continue;
                    }
                    tokensAvailable.await(waitNanos, TimeUnit.NANOSECONDS);
                }
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } finally {
            tokenLock.unlock();
        }
    }

    /**
     * 带超时的令牌获取
     *
     * @param timeout 超时时间
     * @param unit    时间单位
     * @return true 表示获取到令牌，false 表示超时
     */
    public boolean tryAcquire(long timeout, TimeUnit unit) {
        return tryAcquire(1, timeout, unit);
    }

    /**
     * 带超时的令牌获取（多令牌）
     *
     * @param permits 需要的令牌数
     * @param timeout 超时时间
     * @param unit    时间单位
     * @return true 表示获取到足够令牌，false 表示超时
     */
    public boolean tryAcquire(int permits, long timeout, TimeUnit unit) {
        if (permits <= 0) {
            throw new IllegalArgumentException("Permits must be positive");
        }

        long deadline = System.nanoTime() + unit.toNanos(timeout);
        tokenLock.lock();
        try {
            while (true) {
                if (System.nanoTime() > deadline) {
                    return false;
                }

                refillTokens();
                long currentTokens = availableTokens.get();

                if (currentTokens >= permits) {
                    if (availableTokens.compareAndSet(currentTokens, currentTokens - permits)) {
                        return true;
                    }
                } else {
                    // 计算安全等待时间（最小值：令牌等待和超时等待）
                    long safeWait = Math.min(
                            nextRefillNanos - System.nanoTime(),
                            deadline - System.nanoTime()
                    );

                    if (safeWait <= 0) {
                        return false;
                    }

                    tokensAvailable.await(safeWait, TimeUnit.NANOSECONDS);
                }
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return false;
        } finally {
            tokenLock.unlock();
        }
    }

    /**
     * 令牌补充循环
     */
    private void refillTokenLoop() {
        while (!Thread.currentThread().isInterrupted()) {
            try {
                TimeUnit.NANOSECONDS.sleep(refillIntervalNanos);
                refillTokens();
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                break;
            }
        }
    }

    /**
     * 令牌补充逻辑
     */
    private void refillTokens() {
        tokenLock.lock();
        try {
            long now = System.nanoTime();
            if (now < nextRefillNanos) {
                return;
            }
            synchronized (availableTokens) {
                // 计算需要补充的令牌数
                long elapsed = now - nextRefillNanos + refillIntervalNanos;
                long refillCount = elapsed / refillIntervalNanos;

                if (refillCount > 0) {
                    long newTokens = Math.min(maxBurst, availableTokens.get() + refillCount);
                    availableTokens.set(newTokens);
                    nextRefillNanos = nextRefillNanos + refillCount * refillIntervalNanos;

                    // 唤醒等待令牌的线程
                    tokensAvailable.signalAll();
                }
            }
        } finally {
            tokenLock.unlock();
        }
    }

    /**
     * 获取当前可用令牌数（快照）
     */
    public long getAvailableTokens() {
        refillTokens(); // 刷新后再获取
        return availableTokens.get();
    }

    /**
     * 关闭限流器资源
     */
    public void shutdown() {
        // 无需额外清理，守护线程会自动退出
    }
}