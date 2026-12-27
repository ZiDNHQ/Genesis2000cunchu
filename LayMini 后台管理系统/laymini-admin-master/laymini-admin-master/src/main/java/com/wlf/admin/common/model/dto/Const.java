package com.wlf.admin.common.model.dto;

import cn.hutool.crypto.digest.MD5;
import lombok.Getter;

/**
 * 常量枚举在一起的类
 */
public class Const {
    /**
     * 用户密码加密用Md5
     */
    public static MD5 md5 = MD5.create();

    /**
     * 功能描述: 定时任务bean需要加上这个即可在前台获取
     */
    public static final String TaskBeanKey = "task_";

}
