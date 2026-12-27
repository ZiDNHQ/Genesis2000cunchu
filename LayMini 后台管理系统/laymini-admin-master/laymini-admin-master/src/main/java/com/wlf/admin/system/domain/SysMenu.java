package com.wlf.admin.system.domain;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.io.Serializable;
import java.math.BigInteger;

@Data
@TableName(value = "sys_menu")
public class SysMenu implements Serializable {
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
     * 名称
     */
    @TableField(value = "`name`")
    private String name;

    /**
     * 图标
     */
    @TableField(value = "menu_icon")
    private String menuIcon;

    /**
     * 菜单类型,menu,button,menu类型下添加菜单自动变目录，button下不可添加目录以及按钮，
     */
    @TableField(value = "`type`")
    private String type;
    /**
     * 路径
     */
    @TableField(value = "url")
    private String url;

    /**
     * 权限编码
     */
    @TableField(value = "auth")
    private String auth;

    /**
     * 跳转方式
     */
    @TableField(value = "target")
    private String target;

    /**
     * 排序
     */
    @OrderBy(asc = true)
    @TableField(value = "sort")
    private Integer sort;

    /**
     * 排序
     */
    @TableField(value = "`remark`")
    private String remark;

    /**
     * 状态,0启用，1禁用
     */
    @TableField(value = "`status`")
    private String status;

    private static final long serialVersionUID = 1L;
}