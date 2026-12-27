package com.wlf.admin.common.model.em;

import lombok.Getter;

@Getter
public enum IntervalUnit {
    _0(0, "毫秒"),
    _1(1, "秒"),
    _2(2, "分钟"),
    _3(3, "小时"),
    ;
    private final Integer value;
    private final String desc;

    IntervalUnit(Integer value, String desc) {
        this.value = value;
        this.desc = desc;
    }
}
