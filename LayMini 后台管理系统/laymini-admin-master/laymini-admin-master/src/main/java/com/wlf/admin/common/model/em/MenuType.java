package com.wlf.admin.common.model.em;

import lombok.Getter;

/**
 * 菜单类型
 */
@Getter
public enum MenuType {
    menu("菜单"),
    button("按钮"),
    none("隐藏"),
    ;
    private final String desc;

    MenuType(String desc) {
        this.desc = desc;
    }
}
