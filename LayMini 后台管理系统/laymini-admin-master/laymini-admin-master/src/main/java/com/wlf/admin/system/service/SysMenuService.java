package com.wlf.admin.system.service;

import cn.hutool.core.lang.tree.Tree;
import cn.hutool.core.lang.tree.TreeNodeConfig;
import cn.hutool.core.lang.tree.TreeUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.extra.spring.SpringUtil;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wlf.admin.common.model.dto.CacheKey;
import com.wlf.admin.common.model.em.BaseStatus;
import com.wlf.admin.common.util.ServerExp;
import com.wlf.admin.system.domain.SysMenu;
import com.wlf.admin.system.mapper.SysMenuMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.cache.annotation.CacheConfig;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@CacheConfig(cacheNames = CacheKey.menu)
@RequiredArgsConstructor(onConstructor_ = @Autowired)
public class SysMenuService extends ServiceImpl<SysMenuMapper, SysMenu> {


    public List<Tree<Long>> getList(SysMenu menu) {
        List<SysMenu> list = this.lambdaQuery()
                .like(StrUtil.isNotBlank(menu.getName()), SysMenu::getName, menu.getName())
                .like(StrUtil.isNotBlank(menu.getUrl()), SysMenu::getUrl, menu.getUrl())
                .list();
        ArrayList<SysMenu> parentMenu = new ArrayList<>();
        list.forEach(i -> reverseMenu(i, parentMenu));
        list.addAll(parentMenu);
        return TreeUtil.build(list, 0L,
                (treeNode, tree) -> {
                    tree.setId(treeNode.getId());
                    tree.setParentId(treeNode.getPid());
                    tree.setWeight(treeNode.getSort());
                    tree.setName(treeNode.getName());
                    tree.putExtra("menuIcon", treeNode.getMenuIcon());
                    tree.putExtra("url", treeNode.getUrl());
                    tree.putExtra("type", treeNode.getType());
                    tree.putExtra("auth", treeNode.getAuth());
                    tree.putExtra("sort", treeNode.getSort());
                    tree.putExtra("remark", treeNode.getRemark());
                });
    }

    @Cacheable(key = "#id")
    public SysMenu get(Long id) {
        return this.getById(id);
    }

    /**
     * 功能描述: 向上递归直到根节点
     *
     * @author wlf 2023/9/5 10:14
     */
    private void reverseMenu(SysMenu organ, List<SysMenu> organs) {
        organs.add(organ);
        SysMenu pOrgan = SpringUtil.getBean(this.getClass()).get(organ.getPid());
        if (pOrgan != null) {
            reverseMenu(pOrgan, organs);
        }
    }

    /**
     * 删除菜单
     */
    @CacheEvict(key = "#id")
    public void del(Long id) {
        // 判断是否有子集，有的话禁止删除
        if (this.lambdaQuery().eq(SysMenu::getPid, id).count() > 0) {
            throw new ServerExp("菜单存在子集无法删除!");
        }
        this.removeById(id);
    }


    public SysMenu add(SysMenu menu) {
        this.save(menu);
        return menu;
    }


    @CacheEvict(key = "#menu.id")
    public void update(SysMenu menu) {
        this.updateById(menu);
    }

    /**
     * 获取菜单树
     */
    public List<Tree<Long>> menuTree() {
        TreeNodeConfig tConfig = new TreeNodeConfig();
        // 自定义属性名 都要默认值的
        tConfig.setIdKey("id");
        tConfig.setChildrenKey("children");
        tConfig.setNameKey("title");
        return TreeUtil.build(this.list(), 0L, tConfig,
                (treeNode, tree) -> {
                    tree.setId(treeNode.getId());
                    tree.setParentId(treeNode.getPid());
                    tree.setWeight(treeNode.getSort());
                    tree.setName(treeNode.getName());
                    tree.putExtra("spread", true);
                });
    }

    /**
     * 功能描述: 处理树结构
     *
     * @author wlf 2025/5/10 09:22
     */
    public List<Tree<Long>> xmSelectTree(List<SysMenu> menus) {
        TreeNodeConfig tConfig = new TreeNodeConfig();
        // 自定义属性名 都要默认值的
        tConfig.setIdKey("value");
        tConfig.setChildrenKey("children");
        tConfig.setNameKey("name");
        List<Long> organIds = menus.stream().map(SysMenu::getId).toList();
        // 过滤出顶层ID
        Set<Long> pidList = menus.stream().map(SysMenu::getPid).filter(pid -> !organIds.contains(pid)).collect(Collectors.toSet());
        List<Tree<Long>> xmSelectList = new ArrayList<>();
        for (Long pid : pidList) {
            xmSelectList.addAll(TreeUtil.build(menus, pid, tConfig,
                    (treeNode, tree) -> {
                        tree.setId(treeNode.getId());
                        tree.setParentId(treeNode.getPid());
                        tree.setWeight(treeNode.getSort());
                        tree.setName(treeNode.getName());
                        tree.putExtra("disabled", treeNode.getStatus().equals(BaseStatus.disable.getCode()));
                    }));
        }
        return xmSelectList;
    }
}
