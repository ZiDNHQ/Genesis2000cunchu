package com.wlf.admin.module.pay.demo;

import cn.hutool.core.date.DateUtil;
import lombok.extern.slf4j.Slf4j;

import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * 多线程批量处理大ListDemo
 *
 * @author wlf 2025/5/29 09:01
 */
@Slf4j
public class MultiThreadListProcessor {

    // 多线程执行引擎
    public static <T> void process(List<T> dataList,
                                   DataProcessor<T> processor,
                                   int threadNum) {

        int total = dataList.size();
        ExecutorService executor = Executors.newFixedThreadPool(threadNum);
        ProgressMonitor monitor = new ProgressMonitor(total);
        List<Future<?>> futures = new ArrayList<>();

        // 任务分片策略：动态任务领取 (避免数据倾斜)
        BlockingQueue<Integer> taskQueue = new LinkedBlockingQueue<>();
        for (int i = 0; i < total; i++) taskQueue.add(i);

        // 提交任务
        for (int i = 0; i < threadNum; i++) {
            futures.add(executor.submit(() -> {
                while (!taskQueue.isEmpty()) {
                    Integer index = taskQueue.poll();
                    if (index == null) break;

                    try {
                        processor.process(dataList.get(index));
                        monitor.update();
                    } catch (Exception e) {
                        System.err.println("\nError processing index " + index + ": " + e.getMessage());
                    }
                }
            }));
        }

        // 等待所有任务完成
        for (Future<?> future : futures) {
            try {
                future.get();
            } catch (ExecutionException e) {
                System.err.println("Task failed: " + e.getCause().getMessage());
            } catch (InterruptedException e) {
                System.err.println("Task interrupted: " + e.getMessage());
            }
        }
        executor.shutdown();
        try {
            executor.awaitTermination(1, TimeUnit.MINUTES);
        } catch (InterruptedException e) {
            System.err.println("Task interrupted: " + e.getMessage());
        }

        System.out.println("\nAll tasks completed!");
    }

    // 示例使用
    public static void main(String[] args) {
        // 生成测试数据
        List<Integer> dataList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) dataList.add(i);
        // 定义处理逻辑
        DataProcessor<Integer> processor = data -> {
            // 模拟耗时操作
            Thread.sleep(100);
            log.info("Processed: " + data);
            // 此处添加实际业务逻辑
            // if (data % 50 == 0) throw new Exception("Test exception for data: " + data);
        };
        long current = DateUtil.current();
        // 启动处理（使用4线程）
        process(dataList, processor, 8);
        log.info("耗时 time: {}", DateUtil.current() - current);
    }

    // 数据处理器接口
    public interface DataProcessor<T> {
        void process(T data) throws Exception;
    }

    // 线程安全的进度监控器
    private static class ProgressMonitor {
        private final AtomicInteger processedCount = new AtomicInteger(0);
        private final int total;

        public ProgressMonitor(int total) {
            this.total = total;
        }

        public void update() {
            int current = processedCount.incrementAndGet();
            if (current % 100 == 0 || current == total) { // 每处理100条或完成时打印进度
                System.out.printf("\rProcessing: %d/%d (%.1f%%)",
                        current, total, (current * 100.0 / total));
            }
        }
    }
}