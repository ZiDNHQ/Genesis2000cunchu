package com.wlf.admin;

import java.util.function.Consumer;

public class ApiRequestTask {
    private final Runnable task;          // 实际请求逻辑（如调用HTTP接口）
    private final Consumer<Object> callback; // 回调函数处理结果

    public ApiRequestTask(Runnable task, Consumer<Object> callback) {
        this.task = task;
        this.callback = callback;
    }

    public void execute() {
        try {
            task.run();
            // 假设获取到结果（此处简化，实际需异步处理）
            Object result = "Success";
            callback.accept(result);
        } catch (Exception e) {
            callback.accept(e);
        }
    }
}