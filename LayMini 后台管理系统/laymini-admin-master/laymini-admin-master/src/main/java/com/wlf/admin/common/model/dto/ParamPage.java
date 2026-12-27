package com.wlf.admin.common.model.dto;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.Data;

/**
 * 接收分页的参数
 */
@Data
public class ParamPage {
    //第几页
    private Long page;

    // 一页几条
    private Long limit;

    /**
     * 功能描述: 快速构建分页参数
     *
     * @author wlf 2023/12/4 14:40
     */
    public <T> Page<T> init() {
        return Page.of(this.getPage(), this.getLimit());
    }
}
