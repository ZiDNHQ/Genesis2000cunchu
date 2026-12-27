package com.wlf.admin.system.domain;

import com.baomidou.mybatisplus.annotation.*;

import java.io.Serializable;

import lombok.Data;

/**
 * 系统机构表
 */
@Data
@TableName(value = "sys_organ")
public class SysOrgan implements Serializable {
    /**
     * 主键
     */
    @TableId(value = "id", type = IdType.ASSIGN_ID)
    private Long id;

    /**
     * 父级ID
     */
    @TableField(value = "pid")
    private Long pid;

    /**
     * 机构编号
     */
    @TableField(value = "`organ_no`")
    private String organNo;

    /**
     * 名称
     */
    @TableField(value = "`name`")
    private String name;

    /**
     * 状态,0启用，1禁用
     */
    @TableField(value = "`status`")
    private String status;

    /**
     * 排序
     */
    @OrderBy(asc = true)
    @TableField(value = "sort")
    private Integer sort;

    /**
     * 备注信息
     */
    @TableField(value = "remark")
    private String remark;


    /*状态名称*/
    @TableField(exist = false)
    private String statusName;

    private static final long serialVersionUID = 1L;
}