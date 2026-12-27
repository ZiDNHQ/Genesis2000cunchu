package com.wlf.admin.module.pay.task;



import com.wlf.admin.common.model.dto.Const;
import com.wlf.admin.common.quartz.base.BaseQuartz;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.text.SimpleDateFormat;
import java.util.Date;

/**
 * 定时任务加上这个Const.TaskBeanKey可以在前台种获得输入建议
 */
@Slf4j
@Component(Const.TaskBeanKey+"errorTask")
public class ErrorTask implements BaseQuartz {

    private final SimpleDateFormat FORMAT = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    /**
     * 任务实现
     */
    @Override
    public void run(String params) {
        log.info("Params === >> " + params);
        log.info("当前时间::::" + FORMAT.format(new Date()));
        throw new RuntimeException("异常任务");
    }
}
