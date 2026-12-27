package com.wlf.admin.system.service;

import cn.hutool.core.util.StrUtil;
import cn.hutool.extra.spring.SpringUtil;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.baomidou.mybatisplus.extension.toolkit.Db;
import com.wlf.admin.common.model.dto.CacheKey;
import com.wlf.admin.common.model.dto.ParamPage;
import com.wlf.admin.system.domain.RoleMenu;
import com.wlf.admin.system.domain.SysMenu;
import com.wlf.admin.system.domain.SysRole;
import com.wlf.admin.system.mapper.SysRoleMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.annotation.CacheConfig;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
@CacheConfig(cacheNames = CacheKey.role)
public class SysRoleService extends ServiceImpl<SysRoleMapper, SysRole> {

    private final SysMenuService sysMenuService;


    public Page<SysRole> getList(SysRole role, ParamPage paramPage) {
        return this.lambdaQuery()
                .like(StrUtil.isNotBlank(role.getName()), SysRole::getName, role.getName())
                .page(paramPage.init());
    }

    @Cacheable(key = "#id")
    public SysRole get(Long id) {
        SysRole role = this.getById(id);
        List<RoleMenu> list = Db.lambdaQuery(RoleMenu.class).eq(RoleMenu::getRoleId, id)
                .list();
        List<SysMenu> sysMenus = new ArrayList<>();
        for (RoleMenu roleMenu : list) {
            sysMenus.add(sysMenuService.get(roleMenu.getMenuId()));
        }
        sysMenus = sysMenus.stream().filter(Objects::nonNull).toList();
        role.setSysMenus(sysMenus);
        return role;
    }

    @CacheEvict(key = "#role.id")
    public void update(SysRole role) {
        this.updateById(role);
    }

    public void add(SysRole role) {
        this.save(role);
    }

    /**
     * 根据角色Id获取菜单ID
     */
    public List<Long> getMenuIdById(Long roleId) {
        List<SysMenu> sysMenus = SpringUtil.getBean(this.getClass()).get(roleId).getSysMenus();
        List<Long> pidList = sysMenus.stream().map(SysMenu::getPid).toList();
        return sysMenus.stream().map(SysMenu::getId).filter(id -> !pidList.contains(id)).collect(Collectors.toList());
    }


    @CacheEvict(key = "#roleId")
    @Transactional(rollbackFor = Exception.class)
    public void saveRoleMenu(Long roleId, List<Long> menuIds) {
        Db.lambdaUpdate(RoleMenu.class).eq(RoleMenu::getRoleId, roleId).remove();
        for (Long menuId : menuIds) {
            RoleMenu roleMenu = new RoleMenu();
            roleMenu.setRoleId(roleId);
            roleMenu.setMenuId(menuId);
            Db.save(roleMenu);
        }
    }


    @CacheEvict(key = "#id")
    @Transactional(rollbackFor = Exception.class)
    public void del(Long id) {
        Db.lambdaUpdate(RoleMenu.class).eq(RoleMenu::getRoleId, id).remove();
        this.removeById(id);
    }
}
