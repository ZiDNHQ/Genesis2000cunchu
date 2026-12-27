package com.wlf.admin.common.config;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Getter
@Setter
@Configuration
@ConfigurationProperties(prefix = "sys")
public class SysConfig {
    /**
     * 系统名称
     */
    private String sysName = "LayuiAdmin";


    /**
     * 是否开启登录验证码，默认开启，（负载均衡时不要开，目前无redis情况不支持。）
     */
    private Boolean openCaptcha = true;
}
