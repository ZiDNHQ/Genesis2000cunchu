package com.wlf.admin.system.domain;

import com.baomidou.mybatisplus.annotation.*;

import java.io.Serial;
import java.io.Serializable;
import java.time.LocalDateTime;

import lombok.Data;

/**
 * 字典数据表
 */
@Data
@TableName(value = "sys_dict_data")
public class SysDictData implements Serializable {
    @Serial
    private static final long serialVersionUID = 1L;

    /**
     * 字典数据id
     */
    @TableId(value = "id", type = IdType.ASSIGN_ID)
    private Long id;

    /**
     * 字典id
     */
    @TableField(value = "dict_id")
    private Long dictId;

    /**
     * 字典项值
     */
    @TableField(value = "data_value")
    private String dataValue;

    /**
     * 字典项显示名称
     */
    @TableField(value = "data_label")
    private String dataLabel;

    /**
     * 备注
     */
    @TableField(value = "remark")
    private String remark;

    /**
     * 排序
     */
    @OrderBy(asc = true)
    @TableField(value = "sort")
    private Integer sort;

    /**
     * 状态,0启用，1禁用
     */
    @TableField(value = "`status`")
    private String status;

    /**
     * 创建时间
     */
    @TableField(value = "create_time")
    private LocalDateTime createTime;

    /**
     * 更新时间
     */
    @TableField(value = "update_time")
    private LocalDateTime updateTime;
}