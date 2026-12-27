package com.wlf.admin;

import java.util.concurrent.*;
import java.util.function.Consumer;

public class RateLimitedApiClient {


    private final BlockingQueue<ApiRequestTask> taskQueue = new LinkedBlockingQueue<>();
    private final ScheduledExecutorService scheduler = Executors.newScheduledThreadPool(1);
    private final int maxRequestsPerSecond;

    public RateLimitedApiClient(int maxRequestsPerSecond) {
        this.maxRequestsPerSecond = maxRequestsPerSecond;
        startConsumer();
    }

    /**
     * 提交请求到队列（非阻塞）
     */
    public void submitRequest(Runnable task, Consumer<Object> callback) {
        taskQueue.offer(new ApiRequestTask(task, callback));
    }

    /**
     * 启动消费者线程，按固定速率处理任务
     */
    private void startConsumer() {
        long interval = 1000 / maxRequestsPerSecond;
        scheduler.scheduleAtFixedRate(() -> {
            ApiRequestTask task = taskQueue.poll();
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
}