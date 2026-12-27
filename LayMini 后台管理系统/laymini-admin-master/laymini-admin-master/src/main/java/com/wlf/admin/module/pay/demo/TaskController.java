package com.wlf.admin.module.pay.demo;

import cn.dev33.satoken.annotation.SaIgnore;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class TaskController {

    @Autowired
    private ProducerService producerService;

    @SaIgnore
    // 通过HTTP请求添加任务
    @PostMapping("/addTask")
    public String addTask(@RequestParam String task) throws InterruptedException {
        producerService.produceTask(task);
        return "任务添加成功: " + task;
    }
}