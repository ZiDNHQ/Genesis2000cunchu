package com.wlf.admin.module.pay.demo;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

@Configuration
public class QueueConfig {

    // 定义队列容量（根据需求调整）
    private static final int QUEUE_CAPACITY = 100;

    // 创建内存队列
    @Bean
    public BlockingQueue<String> taskQueue() {
        return new ArrayBlockingQueue<>(QUEUE_CAPACITY);
    }

    // 创建消费者线程池（固定2个线程）
    @Bean
    public ExecutorService consumerExecutor() {
        return Executors.newFixedThreadPool(2);
    }
}