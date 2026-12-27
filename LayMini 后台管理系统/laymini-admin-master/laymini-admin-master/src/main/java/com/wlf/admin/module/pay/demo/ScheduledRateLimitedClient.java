package com.wlf.admin.module.pay.demo;

import lombok.extern.slf4j.Slf4j;


import java.util.concurrent.*;
import java.util.function.Consumer;

/**
 * 频率限流器(定时任务间隔执行形式)
 *
 * @author wlf 2025/5/26 14:26
 */
@Slf4j
public class ScheduledRateLimitedClient {
    private final ScheduledExecutorService scheduler = Executors.newSingleThreadScheduledExecutor();
    private final int maxRequestsPerSecond;
    private final BlockingQueue<RunTask> taskQueue;

    /**
     * @author wlf 2025/5/27 14:40
     */
    public ScheduledRateLimitedClient(int maxRequestsPerSecond, int queueSize) {
        this.maxRequestsPerSecond = maxRequestsPerSecond;
        this.taskQueue = new ArrayBlockingQueue<>(queueSize);
        startConsumer();
    }

    // 测试
    public static void main(String[] args) {
        // 每秒最多处理数量，队列容量
        ScheduledRateLimitedClient scheduledRateLimitedClient = new ScheduledRateLimitedClient(10, 10);
        scheduledRateLimitedClient.startConsumer();
        for (int i = 0; i < 50; i++) {
            int finalI = i;
            scheduledRateLimitedClient.submitRequest(() -> log.info("执行任务，{}", finalI), (r) -> {
            });
        }
    }

    /**
     * 提交请求到队列（非阻塞）
     */
    public void submitRequest(Runnable task, Consumer<Object> callback) {
        try {
            taskQueue.put(new RunTask(task, callback)); // 阻塞直到队列有空位
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        /*
        boolean offer = taskQueue.offer(new RunTask(task, callback));
        if (!offer) {
            log.info("队列已满~ 无法处理!");
        }*/
    }

    /**
     * 启动消费者线程，按固定速率处理任务
     */
    private void startConsumer() {
        // 计算间隔频率
        long interval = 1000 / maxRequestsPerSecond;
        // 以固定的间隔频率执行任务
        scheduler.scheduleAtFixedRate(() -> {
            RunTask task = taskQueue.poll();
            if (task != null) {
                task.execute();
            }
        }, 0, interval, TimeUnit.MILLISECONDS);
    }

    /**
     * 关闭资源
     */
    public void shutdown() {
        scheduler.shutdown();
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
                callback.accept(e);
            }
        }
    }
}