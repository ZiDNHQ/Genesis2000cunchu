package com.wlf.admin.common.model.em;

import lombok.Getter;

@Getter
public enum JobType {
    cron(0, "cron模式"),
    interval(1, "间隔模式"),
    ;
    private final Integer value;
    private final String desc;

    JobType(Integer value, String desc) {
        this.value = value;
        this.desc = desc;
    }
}
