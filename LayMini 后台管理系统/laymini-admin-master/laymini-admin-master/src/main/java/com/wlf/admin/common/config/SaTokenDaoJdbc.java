package com.wlf.admin.common.config;


import cn.dev33.satoken.dao.SaTokenDao;
import cn.dev33.satoken.session.SaSession;
import cn.dev33.satoken.util.SaFoxUtil;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

/**
 * Sa-Token 持久层接口，JDBC 实现类，重启数据不丢失
 *
 * @author wlf
 */
@Service
public class SaTokenDaoJdbc implements SaTokenDao {

    /**
     * 存储数据的集合
     */
    public Map<String, Object> dataMap = JdbcMap.getMap(JdbcMap.MapName.data);

    /**
     * 存储数据过期时间的集合（单位: 毫秒）, 记录所有 key 的到期时间 （注意存储的是到期时间，不是剩余存活时间）
     */
    public Map<String, Long> expireMap = JdbcMap.getMap(JdbcMap.MapName.expire);

    /**
     * 构造函数
     */
    public SaTokenDaoJdbc() {
    }


    // ------------------------ String 读写操作

    @Override
    public String get(String key) {
        clearKeyByTimeout(key);
        return (String) dataMap.get(key);
    }

    @Override
    public void set(String key, String value, long timeout) {
        if (timeout == 0 || timeout <= SaTokenDao.NOT_VALUE_EXPIRE) {
            return;
        }
        dataMap.put(key, value);
        expireMap.put(key, (timeout == SaTokenDao.NEVER_EXPIRE) ? (SaTokenDao.NEVER_EXPIRE) : (System.currentTimeMillis() + timeout * 1000));
    }

    @Override
    public void update(String key, String value) {
        if (getKeyTimeout(key) == SaTokenDao.NOT_VALUE_EXPIRE) {
            return;
        }
        dataMap.put(key, value);
    }

    @Override
    public void delete(String key) {
        dataMap.remove(key);
        expireMap.remove(key);
    }

    @Override
    public long getTimeout(String key) {
        return getKeyTimeout(key);
    }

    @Override
    public void updateTimeout(String key, long timeout) {
        expireMap.put(key, (timeout == SaTokenDao.NEVER_EXPIRE) ? (SaTokenDao.NEVER_EXPIRE) : (System.currentTimeMillis() + timeout * 1000));
    }


    // ------------------------ Object 读写操作

    @Override
    public Object getObject(String key) {
        clearKeyByTimeout(key);
        return dataMap.get(key);
    }

    @Override
    public <T> T getObject(String key, Class<T> classType) {
            return null;
    }

    @Override
    public void setObject(String key, Object object, long timeout) {
        if (timeout == 0 || timeout <= SaTokenDao.NOT_VALUE_EXPIRE) {
            return;
        }
        dataMap.put(key, object);
        expireMap.put(key, (timeout == SaTokenDao.NEVER_EXPIRE) ? (SaTokenDao.NEVER_EXPIRE) : (System.currentTimeMillis() + timeout * 1000));
    }

    @Override
    public void updateObject(String key, Object object) {
        if (getKeyTimeout(key) == SaTokenDao.NOT_VALUE_EXPIRE) {
            return;
        }
        dataMap.put(key, object);
    }

    @Override
    public void deleteObject(String key) {
        dataMap.remove(key);
        expireMap.remove(key);
    }

    @Override
    public long getObjectTimeout(String key) {
        return getKeyTimeout(key);
    }

    @Override
    public void updateObjectTimeout(String key, long timeout) {
        expireMap.put(key, (timeout == SaTokenDao.NEVER_EXPIRE) ? (SaTokenDao.NEVER_EXPIRE) : (System.currentTimeMillis() + timeout * 1000));
    }

    @Override
    public SaSession getSession(String sessionId) {
        return null;
    }

    @Override
    public void setSession(SaSession session, long timeout) {

    }

    @Override
    public void updateSession(SaSession session) {

    }

    @Override
    public void deleteSession(String sessionId) {

    }

    @Override
    public long getSessionTimeout(String sessionId) {
        return 0;
    }

    @Override
    public void updateSessionTimeout(String sessionId, long timeout) {

    }


    // ------------------------ Session 读写操作
    // 使用接口默认实现


    // --------- 会话管理

    @Override
    public List<String> searchData(String prefix, String keyword, int start, int size, boolean sortType) {
        return SaFoxUtil.searchList(expireMap.keySet(), prefix, keyword, start, size, sortType);
    }


    // ------------------------ 以下是一个定时缓存的简单实现，采用：惰性检查 + 异步循环扫描

    // --------- 过期时间相关操作

    /**
     * 如果指定的 key 已经过期，则立即清除它
     *
     * @param key 指定 key
     */
    void clearKeyByTimeout(String key) {
        Long expirationTime = expireMap.get(key);
        // 清除条件：
        // 		1、数据存在。
        // 		2、不是 [ 永不过期 ]。
        // 		3、已经超过过期时间。
        if (expirationTime != null && expirationTime != SaTokenDao.NEVER_EXPIRE && expirationTime < System.currentTimeMillis()) {
            dataMap.remove(key);
            expireMap.remove(key);
        }
    }

    /**
     * 获取指定 key 的剩余存活时间 （单位：秒）
     *
     * @param key 指定 key
     * @return 这个 key 的剩余存活时间
     */
    long getKeyTimeout(String key) {
        // 由于数据过期检测属于惰性扫描，很可能此时这个 key 已经是过期状态了，所以这里需要先检查一下
        clearKeyByTimeout(key);

        // 获取这个 key 的过期时间
        Long expire = expireMap.get(key);

        // 如果 expire 数据不存在，说明框架没有存储这个 key，此时返回 NOT_VALUE_EXPIRE
        if (expire == null) {
            return SaTokenDao.NOT_VALUE_EXPIRE;
        }

        // 如果 expire 被标注为永不过期，则返回 NEVER_EXPIRE
        if (expire == SaTokenDao.NEVER_EXPIRE) {
            return SaTokenDao.NEVER_EXPIRE;
        }

        // ---- 代码至此，说明这个 key 是有过期时间的，且未过期，那么：

        // 计算剩余时间并返回 （过期时间戳 - 当前时间戳） / 1000 转秒
        long timeout = (expire - System.currentTimeMillis()) / 1000;

        // 小于零时，视为不存在
        if (timeout < 0) {
            dataMap.remove(key);
            expireMap.remove(key);
            return SaTokenDao.NOT_VALUE_EXPIRE;
        }
        return timeout;
    }

}
