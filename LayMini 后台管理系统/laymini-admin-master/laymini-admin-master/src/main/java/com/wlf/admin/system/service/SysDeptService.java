package com.wlf.admin.system.service;

import cn.dev33.satoken.stp.StpUtil;
import cn.hutool.core.collection.ListUtil;
import cn.hutool.core.lang.Dict;
import cn.hutool.core.lang.tree.Tree;
import cn.hutool.core.lang.tree.TreeNodeConfig;
import cn.hutool.core.lang.tree.TreeUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.extra.spring.SpringUtil;
import cn.hutool.http.HtmlUtil;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.baomidou.mybatisplus.extension.toolkit.Db;
import com.wlf.admin.common.model.dto.CacheKey;
import com.wlf.admin.common.model.em.BaseStatus;
import com.wlf.admin.common.model.em.UserStatus;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.domain.*;
import com.wlf.admin.system.mapper.SysDeptMapper;
import com.wlf.admin.system.mapper.SysOrganMapper;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheConfig;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@CacheConfig(cacheNames = CacheKey.dept)
@RequiredArgsConstructor
public class SysDeptService extends ServiceImpl<SysDeptMapper, SysDept> {

    public List<Tree<Long>> getList(SysDept dept) {
        List<SysDept> list = this.lambdaQuery()
                .like(StrUtil.isNotBlank(dept.getName()), SysDept::getName, dept.getName())
                .like(StrUtil.isNotBlank(dept.getDeptNo()), SysDept::getDeptNo, dept.getDeptNo())
                .list();
        ArrayList<SysDept> deptList = new ArrayList<>();
        list.forEach(i -> reverseOrgan(i, deptList));
        list.addAll(deptList);
        return TreeUtil.build(list, 0L,
                (treeNode, tree) -> {
                    tree.setId(treeNode.getId());
                    tree.setParentId(treeNode.getPid());
                    tree.setWeight(treeNode.getSort());
                    tree.setName(treeNode.getName());
                    tree.putExtra("organNo", treeNode.getDeptNo());
                    tree.putExtra("status", treeNode.getStatus());
                    tree.putExtra("sort", treeNode.getSort());
                    tree.putExtra("remark", treeNode.getRemark());
                });
    }

    @Cacheable(key = "#id")
    public SysDept get(Long id) {
        return this.getById(id);
    }

    /**
     * 删除菜单
     */
    @CacheEvict(key = "#id")
    public void del(Long id) {
        // 判断是否有子集，有的话禁止删除
        if (this.lambdaQuery().eq(SysDept::getPid, id).count() > 0) {
            throw new RuntimeException("机构存在子集无法删除!");
        }
        this.removeById(id);
    }


    public SysDept add(SysDept dept) {
        this.save(dept);
        return dept;
    }

    @CacheEvict(key = "#dept.id")
    public void update(SysDept dept) {
        this.updateById(dept);
    }


    /**
     * 根据用户查询该用户所拥有的所有机构
     * 一般用来做权限校验用
     */
    public List<SysDept> getOrganListByUserId(Long userId) {
        List<Long> deptIds = Db.lambdaQuery(UserDept.class).eq(UserDept::getUserId, userId).list().stream().map(UserDept::getDeptId).toList();
        List<SysDept> sysOrgans = new ArrayList<>();
        for (Long deptId : deptIds) {
            SysDept dept = SpringUtil.getBean(this.getClass()).get(deptId);
            if (dept == null) {
                continue;
            }
            sysOrgans.addAll(this.getBaseMapper().recursionTree(dept.getId()));
        }
        return sysOrgans;
    }

    /**
     * 根据用户ID获取该用户拥有的机构Id
     */
    public List<Long> getOrganIdsByUserId(Long userId) {
        return SpringUtil.getBean(this.getClass())
                .getOrganListByUserId(userId).stream().map(SysDept::getId).collect(Collectors.toList());
    }


    /**
     * 获取登录用户拥有的机构信息
     */
    public List<SysDept> getOrganListByLoginUser() {
        return SpringUtil.getBean(this.getClass())
                .getOrganListByUserId(StpUtil.getLoginIdAsLong());
    }

    /**
     * 获取登录用户拥有的机构Id
     */
    public List<Long> getOrganIdsByLoginUser() {
        return getOrganIdsByUserId(StpUtil.getLoginIdAsLong());
    }

    /**
     * 下根据登录用户获取拉机构查询树结构
     */
    public List<Tree<Long>> getTreeByLoginUser() {
        List<SysDept> organs = getOrganListByLoginUser();
        if (organs.isEmpty()) {
            return new ArrayList<>();
        }
        return xmSelectTree(organs);
    }

    /**
     * 功能描述: 获取登录用户所拥有机构树JSON字符串
     *
     * @author wlf 2024/1/23 17:31
     */
    public String getTreeByLoginUserJsonStr() {
        return JSON.toJSONStr(getTreeByLoginUser());
    }


    /**
     * 功能描述: 向上递归直到根节点
     *
     * @author wlf 2023/9/5 10:14
     */
    private void reverseOrgan(SysDept organ, List<SysDept> organs) {
        organs.add(organ);
        SysDept pOrgan = SpringUtil.getBean(this.getClass()).get(organ.getPid());
        if (pOrgan != null) {
            reverseOrgan(pOrgan, organs);
        }
    }


    /**
     * 如果传空字符串，或者[]，则使用默认ID范围，如果默认ID范围为空，则返回[-1L]，查询不出数据
     * 接受前端传来的查询ID字符串，获取机构IDS,JSON字符串
     */
    public List<Long> getByIdsStr(String organIdsStr) {
        List<Long> organIds;
        if (StrUtil.isNotBlank(organIdsStr)) {
            List<Long> longList = JSON.parseArray(HtmlUtil.unescape(organIdsStr), Long.class);
            if (longList.isEmpty()) {
                organIds = this.getOrganIdsByLoginUser();
            } else {
                organIds = longList;
            }
        } else {
            organIds = this.getOrganIdsByLoginUser();
        }
        return organIds.isEmpty() ? ListUtil.of(-1L) : organIds;
    }

    /**
     * 描述: 数据权限查询
     *
     * @author wlf 2025/4/14 18:31
     */
    public static List<Long> handleOrganIdStr(String organIdStr) {
        return SpringUtil.getBean(SysOrganService.class).getByIdsStr(organIdStr);
    }

    /**
     * 功能描述: info页面所需数据
     *
     * @author wlf 2024/2/1 17:18
     */
    public Dict infoData(Long id) {
        record Item(
                String title,
                String value,
                Boolean disabled
        ) {
        }
        return Dict.create()
                .set("all", Db.lambdaQuery(SysUser.class).list()
                        .stream().map(i -> new Item(i.getName(), i.getId().toString(), i.getStatus().equals(UserStatus.disable.name()))).collect(Collectors.toList()))
                .set("organUser", Db.lambdaQuery(UserOrgan.class).eq(UserOrgan::getOrganId, id).list()
                        .stream().map(UserOrgan::getUserId).collect(Collectors.toList()))
                ;
    }


    /**
     * 功能描述: 处理树结构
     *
     * @author wlf 2025/5/10 09:22
     */
    public List<Tree<Long>> xmSelectTree(List<SysDept> organs) {
        TreeNodeConfig tConfig = new TreeNodeConfig();
        // 自定义属性名 都要默认值的
        tConfig.setIdKey("value");
        tConfig.setChildrenKey("children");
        tConfig.setNameKey("name");
        List<Long> organIds = organs.stream().map(SysDept::getId).toList();
        // 过滤出顶层ID
        Set<Long> pidList = organs.stream().map(SysDept::getPid).filter(pid -> !organIds.contains(pid)).collect(Collectors.toSet());
        List<Tree<Long>> xmSelectList = new ArrayList<>();
        for (Long pid : pidList) {
            xmSelectList.addAll(TreeUtil.build(organs, pid, tConfig,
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
