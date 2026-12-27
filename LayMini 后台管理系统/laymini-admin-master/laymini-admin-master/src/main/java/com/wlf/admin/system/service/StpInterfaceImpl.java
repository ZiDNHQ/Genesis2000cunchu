package com.wlf.admin.system.service;

import cn.dev33.satoken.stp.StpInterface;
import cn.dev33.satoken.stp.StpUtil;
import cn.hutool.json.JSONUtil;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.common.util.UserContext;
import com.wlf.admin.system.domain.SysMenu;
import com.wlf.admin.system.domain.SysRole;
import com.wlf.admin.system.model.SysUserDO;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

/**
 * 自定义权限加载接口实现类
 */
@Slf4j
@Service
@RequiredArgsConstructor(onConstructor_ = @Autowired)
public class StpInterfaceImpl implements StpInterface {
    private final SysMenuService menuService;
    private final SysUserService sysUserService;
    private final SysRoleService sysRoleService;

    /**
     * 返回一个账号所拥有的权限码集合
     */
    @Override
    public List<String> getPermissionList(Object loginId, String loginType) {
        //有小可爱喜欢乱玩，超级管理员不受权限管理，默认全部菜单
        if (UserContext.isAdmin(Long.valueOf(loginId.toString()))) {
            log.debug("超级管理员不受权限管理，默认全部菜单");
            return menuService.list().stream().map(SysMenu::getAuth).toList();
        }
        ArrayList<String> permList = new ArrayList<>();
        List<String> roleList = StpUtil.getRoleList();

        roleList.forEach(role -> {
            SysRole sysRole = sysRoleService.get(Long.valueOf(role));
            sysRole.getSysMenus().forEach(sysMenu -> permList.add(sysMenu.getAuth()));
        });
        if (permList.isEmpty()) {
            throw new RuntimeException("当前用户没有分配任何权限，无法访问系统");
        }
        return permList;
    }

    /**
     * 返回一个账号所拥有的角色标识集合 (权限与角色可分开校验)
     */
    @Override
    public List<String> getRoleList(Object loginId, String loginType) {
        SysUserDO sysUserDO = sysUserService.get(Long.valueOf(loginId + ""));
        if (JSONUtil.isTypeJSON(sysUserDO.getRoleIdsStr())) {
            return JSON.parseArray(sysUserDO.getRoleIdsStr(), String.class);
        }
        return List.of();
    }
}
