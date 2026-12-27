package com.wlf.admin.common.model.em;

import cn.hutool.core.lang.Assert;
import com.baomidou.mybatisplus.annotation.EnumValue;
import com.fasterxml.jackson.annotation.JsonValue;
import lombok.Getter;
import lombok.RequiredArgsConstructor;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 功能描述: 基础状态信息
 *
 * @author wlf 2025/5/8 20:58
 */

@Getter
@RequiredArgsConstructor
public enum BaseStatus {
    enable("0", "启用"),
    disable("1", "禁用"),
    ;

    @EnumValue
    @JsonValue // 标记响应json值
    private final String code;
    private final String desc;


    public static List<BaseStatus> list() {
        return List.of(values());
    }

    public static Map<String, String> map() {
        HashMap<String, String> map = new HashMap<>();
        list().forEach(i -> map.put(i.getCode(), i.getDesc()));
        return map;
    }

    public static String getDesc(String code) {
        String s = map().get(code);
        Assert.notEmpty(s, "枚举值错误");
        return s;
    }
}
