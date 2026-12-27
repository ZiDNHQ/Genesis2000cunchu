package com.wlf.admin.common.model.dto;


/**
 * 功能描述: XmSelect载体
 *
 * @author wlf 2025/5/8 21:13
 */
public record XmSelectDTO(
        /*标签值*/
        String value,
        /*标签名*/
        String name,
        /*是否禁用*/
        Boolean disabled,
        /*是否选中*/
        Boolean selected
) {
}
