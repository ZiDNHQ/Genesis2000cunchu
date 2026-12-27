package com.wlf.admin.module.pay.demo;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Service;

import jakarta.annotation.PreDestroy;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.ExecutorService;

@Service
public class ConsumerService {

    @Autowired
    private BlockingQueue<String> taskQueue;

    @Autowired
    private ExecutorService consumerExecutor;

    // Store the submitted tasks for proper shutdown
    private volatile boolean running = true;

    // 应用启动后自动启动消费者
    @EventListener(ApplicationReadyEvent.class)
    public void startConsumers() {
        consumerExecutor.submit(this::processTask);
        consumerExecutor.submit(this::processTask); // 启动两个消费者线程
    }

    // 消费任务
    private void processTask() {
        while (running) {
            try {
                String task = taskQueue.take();  // 队列空时阻塞等待
                System.out.println("[消费者] 处理任务: " + task + " (线程: " + Thread.currentThread().getName() + ")");
                Thread.sleep(1000);  // 模拟耗时操作
            } catch (InterruptedException e) {
                // If interrupted, check if we should still be running
                if (!running) {
                    Thread.currentThread().interrupt();
                    break;
                }
            }
        }
    }

    // Properly shutdown the service when the application stops
    @PreDestroy
    public void shutdown() {
        running = false;
        consumerExecutor.shutdownNow();
    }
}