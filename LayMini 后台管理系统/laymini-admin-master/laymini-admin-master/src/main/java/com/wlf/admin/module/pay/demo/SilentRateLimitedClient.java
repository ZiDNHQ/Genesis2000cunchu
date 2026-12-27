package com.wlf.admin.module.pay.demo;

import lombok.extern.slf4j.Slf4j;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicLong;
import java.util.concurrent.locks.Condition;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;
import java.util.function.Consumer;

/**
 * 频率限流器(令牌桶形式阻塞式队列)
 *
 * @author wlf 2025/5/27 15:17
 */
@Slf4j
public class SilentRateLimitedClient {
    private final BlockingQueue<RunTask> taskQueue;
    private final ExecutorService workerPool;
    private final AtomicLong availableTokens;
    private final Lock tokenLock = new ReentrantLock();
    private final Condition tokensAvailable = tokenLock.newCondition();
    private final long refillIntervalNanos;
    private final long maxBurst;
    private volatile long nextRefillNanos;

    /**
     * @param maxRequestsPerSecond 每秒最大请求数
     * @param queueCapacity        队列容量（必须 ≥1）
     */
    public SilentRateLimitedClient(int maxRequestsPerSecond, int queueCapacity) {
        this.maxBurst = maxRequestsPerSecond;
        this.availableTokens = new AtomicLong(maxRequestsPerSecond);
        this.taskQueue = new ArrayBlockingQueue<>(queueCapacity);
        this.workerPool = Executors.newWorkStealingPool();
        this.refillIntervalNanos = TimeUnit.SECONDS.toNanos(1) / maxRequestsPerSecond;
        this.nextRefillNanos = System.nanoTime() + refillIntervalNanos;

        // 令牌补充线程
        Executors.newSingleThreadScheduledExecutor().scheduleAtFixedRate(
                this::refillTokens,
                refillIntervalNanos, refillIntervalNanos, TimeUnit.NANOSECONDS
        );

        startSilentBatchConsumer();
    }

    // 测试
    public static void main(String[] args) {
        // 每秒最多处理数量，队列容量
        SilentRateLimitedClient rateLimitedClient = new SilentRateLimitedClient(10, 10);
        rateLimitedClient.startSilentBatchConsumer();
        for (int i = 0; i < 50; i++) {
            int finalI = i;
            rateLimitedClient.submitRequest(() -> log.info("执行任务，{}", finalI), (r) -> {
            });
        }
    }


    /**
     * 提交请求（队列满时静默阻塞，不触发回调）
     */
    public void submitRequest(Runnable task, Consumer<Object> consumer) {
        try {
            taskQueue.put(new RunTask(task, consumer)); // 阻塞直到队列有空位
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        /* boolean offer = taskQueue.offer(new RunTask(task));// 非阻塞式无法添加会跳过
        if (!offer) {
            log.warn("队列已满,无法处理请求");
        }*/
    }

    /**
     * 启动静默批量消费者（不触发超限提示）
     */
    private void startSilentBatchConsumer() {
        new Thread(() -> {
            while (!Thread.currentThread().isInterrupted()) {
                try {
                    // 步骤1: 阻塞直到获取足够令牌
                    int requiredTokens = reserveTokens();

                    // 步骤2: 批量拉取任务（数量=预留令牌数）
                    List<RunTask> batch = new ArrayList<>(requiredTokens);
                    taskQueue.drainTo(batch, requiredTokens);

                    // 步骤3: 执行任务（保证令牌足够）
                    batch.forEach(task ->
                            workerPool.submit(() -> executeTaskSilently(task))
                    );
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        }, "SilentConsumer").start();
    }

    /**
     * 预留令牌（阻塞直到有足够令牌）
     */
    private int reserveTokens() throws InterruptedException {
        tokenLock.lock();
        try {
            while (true) {
                refillTokens();
                long currentTokens = availableTokens.get();

                if (currentTokens > 0) {
                    int batchSize = (int) Math.min(currentTokens, maxBurst);
                    availableTokens.addAndGet(-batchSize);
                    return batchSize;
                } else {
                    tokensAvailable.await(); // 阻塞等待令牌补充
                }
            }
        } finally {
            tokenLock.unlock();
        }
    }

    /**
     * 令牌补充（触发等待线程唤醒）
     */
    private void refillTokens() {
        tokenLock.lock();
        try {
            synchronized (availableTokens) {
                long now = System.nanoTime();
                if (now >= nextRefillNanos) {
                    long elapsed = now - nextRefillNanos + refillIntervalNanos;
                    long refillCount = elapsed / refillIntervalNanos;
                    long newTokens = Math.min(maxBurst, availableTokens.get() + refillCount);

                    availableTokens.set(newTokens);
                    nextRefillNanos += refillCount * refillIntervalNanos;
                    tokensAvailable.signalAll(); // 唤醒所有等待线程
                }
            }
        } finally {
            tokenLock.unlock();
        }
    }

    /**
     * 静默执行任务（不触发任何回调）
     */
    private void executeTaskSilently(RunTask task) {
        try {
            task.task.run();
            task.callback.accept("");
        } catch (Exception e) {
            task.callback.accept(e);
            // 静默处理异常（可选：记录日志）
            log.error("限流器执行任务失败!", e);
        }
    }

    public void shutdown() {
        workerPool.shutdown();
    }

    public static class RunTask {
        private final Runnable task;          // 实际请求逻辑（如调用HTTP接口）
        private final Consumer<Object> callback; // 回调函数处理结果

        public RunTask(Runnable task, Consumer<Object> callback) {
            this.task = task;
            this.callback = callback;
        }

        public void execute() {
            try {
                task.run();
                // 假设获取到结果（此处简化，实际需异步处理）
                Object result = "";
                callback.accept(result);
            } catch (Exception e) {
                log.error("任务执行出错", e);
                callback.accept(e);
            }
        }
    }
}