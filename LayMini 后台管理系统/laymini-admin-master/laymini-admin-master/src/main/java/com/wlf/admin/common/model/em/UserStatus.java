package com.wlf.admin.common.model.em;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

import java.util.List;

/**
 * 用户类型
 */
@Getter
@RequiredArgsConstructor
public enum UserStatus {
    enable("0", "启用"),
    disable("1", "禁用"),
    ;
    private final String code;
    private final String desc;

    public static List<UserStatus> list() {
        return List.of(values());
    }
}
