package com.wlf.admin.module.pay.demo;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.concurrent.BlockingQueue;

@Slf4j
@Service
public class ProducerService {

    @Autowired
    private BlockingQueue<String> taskQueue;

    // 生产任务（外部可调用此方法）
    public void produceTask(String task) throws InterruptedException {
        taskQueue.put(task);  // 队列满时阻塞等待
        log.info("[生产者] 添加任务: {}", task);
    }
}