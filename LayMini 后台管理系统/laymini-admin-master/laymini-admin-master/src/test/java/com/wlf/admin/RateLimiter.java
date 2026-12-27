package com.wlf.admin;

import java.util.ArrayDeque;
import java.util.Deque;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

public class RateLimiter {
    private final Deque<Long> timestamps; // 存储请求时间戳的队列
    private final int maxRequests;       // 时间窗口内允许的最大请求数
    private final long timeWindowMillis; // 时间窗口长度（毫秒）
    private final Lock lock;             // 显式锁，确保线程安全

    public RateLimiter(int maxRequests, long timeWindowMillis) {
        this.timestamps = new ArrayDeque<>(maxRequests);
        this.maxRequests = maxRequests;
        this.timeWindowMillis = timeWindowMillis;
        this.lock = new ReentrantLock();
    }

    /**
     * 判断当前是否允许新的请求
     * @return true 允许请求，false 拒绝请求
     */
    public boolean allowRequest() {
        lock.lock();
        try {
            long currentTime = System.currentTimeMillis();
            // 移除时间窗口外的旧时间戳
            removeExpiredTimestamps(currentTime);
            // 检查当前请求数是否超过限制
            if (timestamps.size() < maxRequests) {
                timestamps.addLast(currentTime);
                return true;
            } else {
                return false;
            }
        } finally {
            lock.unlock();
        }
    }

    /**
     * 清理队列中超出时间窗口的时间戳
     * @param currentTime 当前时间（毫秒）
     */
    private void removeExpiredTimestamps(long currentTime) {
        // 计算时间窗口的起始时间点
        long windowStart = currentTime - timeWindowMillis;
        // 移除队列头部所有早于窗口起始时间的时间戳
        while (!timestamps.isEmpty() && timestamps.peekFirst() < windowStart) {
            timestamps.pollFirst();
        }
    }

    public static void main(String[] args) {
        // 示例：限制每秒最多5次请求
        RateLimiter limiter = new RateLimiter(400, 1000);

        // 模拟请求
        for (int i = 0; i < 1000; i++) {
            System.out.println("Request " + (i + 1) + " allowed? " + limiter.allowRequest());
            try {
                 Thread.sleep(2); // 模拟请求间隔2毫秒
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }
    }
}