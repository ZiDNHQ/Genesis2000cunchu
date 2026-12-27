package com.wlf.admin.system.domain;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.io.Serializable;

/**
 * 系统部门表
 */
@Data
@TableName(value = "sys_dept")
public class SysDept implements Serializable {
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
    @TableField(value = "`dept_no`")
    private String deptNo;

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