package com.wlf.admin.common.run;

import cn.hutool.core.thread.ThreadUtil;
import com.wlf.admin.common.config.CaptchaResourceStore;
import com.wlf.admin.common.config.CleanToken;
import com.wlf.admin.common.freemarker.FreemarkerConfig;
import com.wlf.admin.common.quartz.QuartzStarted;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import jakarta.annotation.Resource;

/**
 * 项目启动后执行方法顺序
 * --@PostConstruct > InitializingBean > ApplicationRunner > CommandLineRunner
 */

@Slf4j
@Component
public class PostRunner implements CommandLineRunner {
    @Resource
    CaptchaResourceStore captchaResourceStore;

    @Override
    public void run(String... args) {
        FreemarkerConfig.init();
        CleanToken.init();
        captchaResourceStore.init();
        log.info("定时任务启动");
        QuartzStarted.init();
    }
}
