package com.wlf.admin.module.pay.demo;

import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicLong;
import java.util.function.Consumer;


/**
 * 非阻塞频率限制队列
 *
 * @author wlf 2025/6/5 15:17
 */
public class OptimizedRateLimiter {
    private final BlockingQueue<RunnableTask> taskQueue;
    private final AtomicLong availableTokens;  // 当前可用令牌数
    private final int maxBurst;                // 桶容量（突发容量）
    private final long refillIntervalNanos;     // 令牌补充间隔（纳秒）
    private final ScheduledExecutorService tokenRefillScheduler;
    private final ExecutorService workerPool;
    private volatile long nextRefillTime;        // 下次补充时间

    public OptimizedRateLimiter(int maxRequestsPerSecond, int queueCapacity) {
        this.maxBurst = maxRequestsPerSecond;
        this.availableTokens = new AtomicLong(maxRequestsPerSecond);
        this.refillIntervalNanos = TimeUnit.SECONDS.toNanos(1) / maxRequestsPerSecond;
        this.taskQueue = new ArrayBlockingQueue<>(queueCapacity);
        this.workerPool = Executors.newFixedThreadPool(Runtime.getRuntime().availableProcessors());
        this.tokenRefillScheduler = Executors.newSingleThreadScheduledExecutor();

        // 启动令牌补充线程
        tokenRefillScheduler.scheduleWithFixedDelay(this::refillTokens,
                0, refillIntervalNanos, TimeUnit.NANOSECONDS);

        // 启动任务消费线程
        startConsumer();
    }

    public static void main(String[] args) {
        // 初始化限流器：1000 QPS，队列容量1000
        OptimizedRateLimiter limiter = new OptimizedRateLimiter(1000, 1000);

        // 模拟并发请求
        for (int i = 0; i < 5000; i++) {
            boolean accepted = limiter.submitRequest(
                    () -> System.out.println("处理请求"),
                    result -> {
                        if (result != null) {
                            System.err.println("请求被拒绝: " + result);
                        }
                    }
            );
            if (!accepted) {
                System.err.println("队列已满，直接拒绝");
            }
        }
    }

    /**
     * 提交请求（非阻塞）
     */
    public boolean submitRequest(Runnable task, Consumer<Object> callback) {
        if (taskQueue.offer(new RunnableTask(task, callback))) {
            return true;
        }
        callback.accept(new RejectedExecutionException("队列已满"));
        return false;
    }

    /**
     * 令牌补充逻辑
     */
    private void refillTokens() {
        long now = System.nanoTime();
        if (now >= nextRefillTime) {
            availableTokens.set(Math.min(maxBurst, availableTokens.get() + 1));
            nextRefillTime = now + refillIntervalNanos;
        }
    }

    /**
     * 任务消费线程（批量处理）
     */
    private void startConsumer() {
        new Thread(() -> {
            while (!Thread.currentThread().isInterrupted()) {
                try {
                    // 批量拉取任务（最多10个）
                    RunnableTask task = taskQueue.poll(10, TimeUnit.MILLISECONDS);
                    if (task != null) {
                        // 非阻塞获取令牌
                        if (availableTokens.getAndUpdate(t -> t > 0 ? t - 1 : t) > 0) {
                            workerPool.submit(() -> {
                                task.run();
                                task.callback().accept(null);
                            });
                        } else {
                            task.callback().accept(new RateLimitExceededException());
                        }
                    }
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        }).start();
    }

    /**
     * 动态调整速率
     */
    public void updateRate(int newRate) {
        long newInterval = TimeUnit.SECONDS.toNanos(1) / newRate;
        tokenRefillScheduler.shutdown();
        this.tokenRefillScheduler.scheduleWithFixedDelay(
                this::refillTokens, 0, newInterval, TimeUnit.NANOSECONDS
        );
    }

    public void shutdown() {
        tokenRefillScheduler.shutdown();
        workerPool.shutdown();
    }

    // 内部任务封装
    private record RunnableTask(Runnable task, Consumer<Object> callback) implements Runnable {
        @Override
        public void run() {
            task.run();
        }
    }

    // 自定义异常
    public static class RateLimitExceededException extends RuntimeException {
        public RateLimitExceededException() {
            super("请求频率超过限制");
        }
    }
}