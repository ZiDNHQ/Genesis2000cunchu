package com.wlf.admin.common.util;

import cn.hutool.cache.CacheUtil;
import cn.hutool.cache.impl.TimedCache;

public class CacheContext {
    // 临时缓存
    public static final TimedCache<String, String> timedCache = CacheUtil.newTimedCache(10000);

    public static void setVal(String key, String value) {
        timedCache.put(key, value);
    }

    public static String getVal(String key) {
        return timedCache.get(key);
    }
}
