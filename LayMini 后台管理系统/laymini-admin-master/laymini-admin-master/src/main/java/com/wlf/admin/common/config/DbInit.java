package com.wlf.admin.common.config;

import cn.hutool.core.collection.ListUtil;
import com.baomidou.mybatisplus.extension.ddl.SimpleDdl;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
public class DbInit extends SimpleDdl {

    /**
     * 执行 SQL 脚本方式
     */
    @Override
    public List<String> getSqlFiles() {
        return ListUtil.of("db/init.sql");
    }
}
