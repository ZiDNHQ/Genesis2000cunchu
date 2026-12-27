package com.wlf.admin.common.util;

import cn.dev33.satoken.stp.StpUtil;

/**
 * 功能描述: 关于用户的一些方法
 *
 * @author wlf 2025/5/8 22:20
 */
public class UserContext {

    /**
     * 功能描述: 是否超级管理员
     *
     * @author wlf 2025/5/8 22:20
     */
    public static Boolean isAdmin(Long userId) {
        return userId != null && userId == 1L;
    }

    /**
     * 功能描述: 判断当前登录用户是否超级管理员
     *
     * @author wlf 2025/5/8 22:20
     */
    public static Boolean isAdmin() {
        long userId = StpUtil.getLoginIdAsLong();
        return userId == 1L;
    }
}
