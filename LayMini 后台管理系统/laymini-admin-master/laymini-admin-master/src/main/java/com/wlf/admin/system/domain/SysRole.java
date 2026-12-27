package com.wlf.admin.system.domain;

import com.baomidou.mybatisplus.annotation.*;

import java.io.Serial;
import java.io.Serializable;
import java.util.List;

import lombok.Data;

/**
 * 角色表
 */
@Data
@TableName(value = "sys_role")
public class SysRole implements Serializable {
    /**
     * 主键
     */
    @TableId(value = "id", type = IdType.ASSIGN_ID)
    private Long id;

    /**
     * 角色名
     */
    @TableField(value = "`name`")
    private String name;


    /**
     *  首页路径-用户配置多个角色时首页路径会随机取一个角色中的首页路径
     */
    @TableField(value = "`home_path`")
    private String homePath;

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
     * 菜单数据
     */
    @TableField(exist = false)
    private List<SysMenu> sysMenus;

    @Serial
    private static final long serialVersionUID = 1L;
}