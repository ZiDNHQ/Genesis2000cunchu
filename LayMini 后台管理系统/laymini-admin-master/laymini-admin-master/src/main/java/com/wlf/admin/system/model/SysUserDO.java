package com.wlf.admin.system.model;

import com.wlf.admin.system.domain.SysDept;
import com.wlf.admin.system.domain.SysOrgan;
import com.wlf.admin.system.domain.SysRole;
import com.wlf.admin.system.domain.SysUser;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 业务中使用的类
 *
 * @author wlf 2025/6/8 06:29
 */
@Getter
@Setter
public class SysUserDO extends SysUser {

    /**
     * 一个承载roleId的载体
     */
    private String roleIdsStr;
    /**
     * 一个承载organId的载体
     */
    private String organIdsStr;

    /**
     * 一个承载deptId的载体
     */
    private String deptIdsStr;

    /**
     * 用户携带角色信息
     */
    private List<SysRole> roleList;

    /**
     * 用户携带机构信息
     */
    private List<SysOrgan> organList;

    /**
     * 用户携带部门信息
     */
    private List<SysDept> deptList;

    /**
     * 查询时间起始
     */
    private LocalDateTime createTimeStart;
    private LocalDateTime createTimeEnd;
}
