package com.wlf.admin.system.domain;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.io.Serializable;

/**
    * 用户部门关联表
    */
@Data
public class UserDept implements Serializable {
    @TableId(value = "id", type = IdType.ASSIGN_ID)
    private Long id;

    /**
     * 部门ID
     */
    private Long deptId;

    /**
     * 菜单ID
     */
    private Long userId;

    private static final long serialVersionUID = 1L;
}