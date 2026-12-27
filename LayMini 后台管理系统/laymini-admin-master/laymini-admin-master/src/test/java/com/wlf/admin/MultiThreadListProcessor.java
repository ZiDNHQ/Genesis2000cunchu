package com.wlf.admin;

import lombok.extern.slf4j.Slf4j;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.LongAdder;

@Slf4j
public class MultiThreadListProcessor {

    // 接口定义
    public interface DataProcessor<T> {
        void process(T data) throws Exception;
    }

    public interface ExceptionHandler {
        void handle(int index, Exception e);
    }

    // 支持外部传入线程池以复用
    public static <T> void process(List<T> dataList,
                                   DataProcessor<T> processor,
                                   ExecutorService executor) {
        processInternal(dataList, processor, executor, null);
    }

    // 基础方法 - JDK 17兼容版本
    public static <T> void process(List<T> dataList,
                                   DataProcessor<T> processor,
                                   int threadNum) {
        ExecutorService executor = null;
        try {
            // JDK 17兼容方式创建线程池
            executor = createFixedThreadPool(threadNum);
            processInternal(dataList, processor, executor, null);
        } finally {
            // 确保资源释放
            if (executor != null) {
                shutdownExecutor(executor);
            }
        }
    }

    // 带自定义异常处理的版本
    public static <T> void processWithHandler(List<T> dataList,
                                             DataProcessor<T> processor,
                                             ExecutorService executor,
                                             ExceptionHandler handler) {
        processInternal(dataList, processor, executor, handler);
    }

    // 核心处理逻辑
    private static <T> void processInternal(List<T> dataList,
                                            DataProcessor<T> processor,
                                            ExecutorService executor,
                                            ExceptionHandler handler) {

        int total = dataList.size();
        if (total == 0) {
            log.info("空列表，无需处理");
            return;
        }

        // 使用LongAdder优化并发性能
        LongAdder completedCount = new LongAdder();
        ProgressMonitor monitor = new ProgressMonitor(total);
        List<Future<?>> futures = new ArrayList<>();
        
        // 创建任务队列
        BlockingQueue<Integer> taskQueue = new LinkedBlockingQueue<>();
        for (int i = 0; i < total; i++) taskQueue.add(i);

        // 计算任务数（基于CPU核心数）
        int numTasks = Math.min(
            Runtime.getRuntime().availableProcessors() * 2, 
            total
        );

        // 提交任务
        for (int i = 0; i < numTasks; i++) {
            futures.add(executor.submit(() -> {
                try {
                    Integer index;
                    while ((index = taskQueue.poll()) != null) {
                        try {
                            processor.process(dataList.get(index));
                        } catch (Exception e) {
                            handleException(handler, index, e);
                        } finally {
                            completedCount.increment();
                            monitor.update(completedCount.sum());
                        }
                    }
                } catch (Throwable t) {
                    log.error("线程执行出错", t);
                }
            }));
        }

        // 等待任务完成
        waitForCompletion(futures, total);
        log.info("处理完成! 已处理: {} 项", completedCount.sum());
    }

    // 创建线程池
    private static ExecutorService createFixedThreadPool(int threadNum) {
        return Executors.newFixedThreadPool(threadNum, new NamedThreadFactory());
    }

    // 自定义异常处理
    private static void handleException(ExceptionHandler handler, int index, Exception e) {
        if (handler != null) {
            handler.handle(index, e);
        } else {
            log.error("处理索引 {} 时出错: {}", index, e.getMessage());
        }
    }

    // 等待任务完成
    private static void waitForCompletion(List<Future<?>> futures, int total) {
        // 基于数据量动态设置超时
        long timeoutSec = Math.min(3600, Math.max(30, total / 100));
        
        for (Future<?> future : futures) {
            try {
                // 等待结果或超时
                future.get(timeoutSec, TimeUnit.SECONDS);
            } catch (TimeoutException e) {
                log.warn("任务超时未完成");
                future.cancel(true);
            } catch (ExecutionException e) {
                log.error("任务执行失败", e.getCause());
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                log.warn("处理被中断");
            }
        }
    }

    // 安全关闭线程池
    private static void shutdownExecutor(ExecutorService executor) {
        executor.shutdown();
        try {
            if (!executor.awaitTermination(30, TimeUnit.SECONDS)) {
                List<Runnable> dropped = executor.shutdownNow();
                log.warn("强制关闭线程池，丢弃 {} 个任务", dropped.size());
            }
        } catch (InterruptedException e) {
            executor.shutdownNow();
            Thread.currentThread().interrupt();
        }
    }

    // JDK 17兼容的测试方法
    public static void main(String[] args) {
        // 生成测试数据
        List<Integer> dataList = new ArrayList<>();
        for (int i = 0; i < 500; i++) dataList.add(i);
        
        // 创建自定义异常处理器
        ExceptionHandler handler = (index, e) -> {
            if (e instanceof RuntimeException) {
                log.warn("业务错误索引 {}: {}", index, e.getMessage());
            } else {
                log.error("系统错误索引 {}: {}", index, e.getMessage());
            }
        };
        
        // 传统线程池使用
        long start = System.currentTimeMillis();
        
        try {
            // 基础处理
            process(dataList, data -> {
                // 模拟处理时间
                Thread.sleep(50);
                // 10%概率模拟错误
                if (data % 10 == 0) {
                    throw new RuntimeException("测试错误: " + data);
                }
                log.debug("已处理: {}", data);
            }, 4); // 使用4个线程
        } catch (Exception e) {
            log.error("处理失败", e);
        }
        
        log.info("耗时: {} ms", System.currentTimeMillis() - start);
        
        // 使用自定义线程池
        ExecutorService customExecutor = createFixedThreadPool(
            Runtime.getRuntime().availableProcessors()
        );
        
        try {
            start = System.currentTimeMillis();
            processWithHandler(
                dataList, 
                data -> {
                    // 模拟耗时处理
                    Thread.sleep(30);
                    // 5%概率模拟错误
                    if (data % 20 == 0) {
                        throw new InterruptedException("模拟中断: " + data);
                    }
                },
                customExecutor,
                handler
            );
            log.info("自定义线程池耗时: {} ms", System.currentTimeMillis() - start);
        } finally {
            shutdownExecutor(customExecutor);
        }
    }

    // 线程安全的进度监控器
    private static class ProgressMonitor {
        private final int total;
        private long lastUpdateTime = System.currentTimeMillis();
        private int updateThreshold = 1;

        public ProgressMonitor(int total) {
            this.total = total;
            // 动态设置更新阈值（每处理1%更新一次）
            this.updateThreshold = Math.max(1, total / 100);
        }

        public void update(long currentCount) {
            // 控制更新频率
            long now = System.currentTimeMillis();
            if (currentCount == total || // 确保最终100%更新
                (currentCount % updateThreshold == 0 && now - lastUpdateTime > 500) || // 每秒最多2次
                (currentCount == 1)) { // 确保第一次更新
            
                synchronized (this) {
                    double percent = (currentCount * 100.0) / total;
                    System.out.printf("\r处理进度: %d/%d (%.1f%%)", 
                                     currentCount, total, percent);
                    lastUpdateTime = now;
                }
            }
        }
    }
    
    // 带命名的线程工厂（不依赖SecurityManager）
    static class NamedThreadFactory implements ThreadFactory {
        private final AtomicInteger threadCount = new AtomicInteger(1);
        private final String namePrefix = "BatchWorker-";

        @Override
        public Thread newThread(Runnable r) {
            Thread t = new Thread(r, namePrefix + threadCount.getAndIncrement());
            t.setDaemon(false);
            t.setPriority(Thread.NORM_PRIORITY);
            return t;
        }
    }
}