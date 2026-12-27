package com.wlf.admin.module.pay.controller;


import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@Slf4j
@RestController
@RequestMapping("/test")
public class TestController {

    @PostMapping("/receiveMessage")
    public ResponseEntity<String> receiveMessage(@RequestBody String message) {
        // 打印收到的消息内容
        log.info("收到来自 IoT Hub 的消息: {}", message);

        // 可以在这里根据业务需求处理消息（例如存储到数据库、触发其他操作等）

        // 返回响应
        return ResponseEntity.ok("消息接收成功");
    }
}
