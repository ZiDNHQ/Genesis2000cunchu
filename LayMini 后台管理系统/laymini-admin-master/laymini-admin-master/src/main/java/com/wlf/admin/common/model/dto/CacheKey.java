package com.wlf.admin.common.model.dto;

import cn.hutool.core.collection.ListUtil;

import java.util.List;

/**
 * 缓存的Key
 */
public class CacheKey {

    // ！！！上面有一个下面就也要有一个，否则无法使用缓存
    public final static String role = "role";
    public final static String menu = "menu";
    public final static String user = "user";
    public final static String organ = "organ";
    public final static String dept = "dept";


    public final static List<String> cacheNames =
            ListUtil.of(
                    role,
                    menu,
                    user,
                    organ,
                    dept);
}
