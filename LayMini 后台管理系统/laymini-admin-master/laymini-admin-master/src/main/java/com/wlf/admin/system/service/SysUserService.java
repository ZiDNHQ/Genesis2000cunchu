package com.wlf.admin.system.service;

import cn.dev33.satoken.stp.StpUtil;
import cn.hutool.core.bean.BeanUtil;
import cn.hutool.core.lang.Assert;
import cn.hutool.core.lang.Dict;
import cn.hutool.core.lang.tree.Tree;
import cn.hutool.core.lang.tree.TreeNodeConfig;
import cn.hutool.core.lang.tree.TreeUtil;
import cn.hutool.core.util.ObjUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.extra.spring.SpringUtil;
import cn.hutool.http.HtmlUtil;
import com.baomidou.mybatisplus.core.toolkit.IdWorker;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.toolkit.Db;
import com.wlf.admin.common.model.dto.CacheKey;
import com.wlf.admin.common.model.dto.Const;
import com.wlf.admin.common.model.dto.ParamPage;
import com.wlf.admin.common.model.dto.XmSelectDTO;
import com.wlf.admin.common.model.em.BaseStatus;
import com.wlf.admin.common.model.em.SerialType;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.common.util.ServerExp;
import com.wlf.admin.system.domain.RoleUser;
import com.wlf.admin.system.domain.SysUser;
import com.wlf.admin.system.domain.UserDept;
import com.wlf.admin.system.domain.UserOrgan;
import com.wlf.admin.system.model.SysUserDO;
import com.wlf.admin.system.repository.SysUserRepository;
import jakarta.annotation.Resource;
import org.springframework.cache.annotation.CacheConfig;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;


@Service
@CacheConfig(cacheNames = CacheKey.user)
public class SysUserService {
    @Resource
    private SysRoleService sysRoleService;
    @Resource
    private SysSerialService serialService;
    @Resource
    private SysOrganService organService;

    @Resource
    private SysDeptService sysDeptService;
    @Resource
    private SysUserRepository sysUserRepository;

    // 默认密码
    final String defaultPasswd = "000000";

    /**
     * 功能描述: 列表数据
     *
     * @author wlf 2023/9/16 21:08
     */
    public AjaxBean getList(SysUserDO user, ParamPage paramPage) {
        Page<SysUser> page = sysUserRepository.lambdaQuery()
                .like(StrUtil.isNotBlank(user.getName()), SysUser::getName, user.getName())
                .like(StrUtil.isNotBlank(user.getLoginNo()), SysUser::getLoginNo, user.getLoginNo())
                .between(ObjUtil.isAllNotEmpty(user.getCreateTimeStart(), user.getCreateTimeEnd()), SysUser::getCreateTime, user.getCreateTimeStart(), user.getCreateTimeEnd())
                .orderByDesc(SysUser::getCreateTime)
                .page(paramPage.init());

        return AjaxBean.okPage(page, SysUserDO.class, (record) -> {
            List<Long> roleIds = Db.lambdaQuery(RoleUser.class).eq(RoleUser::getUserId, record.getId()).list().stream().map(RoleUser::getRoleId).toList();
            if (roleIds.isEmpty()) {
                record.setRoleList(List.of());
            } else {
                record.setRoleList(roleIds.stream().map(sysRoleService::get).toList());
            }
            List<Long> organIds = Db.lambdaQuery(UserOrgan.class).eq(UserOrgan::getUserId, record.getId()).list().stream().map(UserOrgan::getOrganId).toList();
            if (organIds.isEmpty()) {
                record.setOrganList(List.of());
            } else {
                record.setOrganList(organIds.stream().map(organService::get).toList());
            }
            List<Long> deptIds = Db.lambdaQuery(UserDept.class).eq(UserDept::getUserId, record.getId()).list().stream().map(UserDept::getDeptId).toList();
            if (deptIds.isEmpty()) {
                record.setDeptList(List.of());
            } else {
                record.setDeptList(deptIds.stream().map(sysDeptService::get).toList());
            }
        });
    }

    /**
     * 功能描述: 获取单个
     *
     * @author wlf 2023/9/16 21:08
     */
    @Cacheable(key = "#id")
    public SysUserDO get(Long id) {
        SysUser user = sysUserRepository.getById(id);
        SysUserDO sysUserDO = BeanUtil.copyProperties(user, SysUserDO.class);
        sysUserDO.setRoleIdsStr(JSON.toJSONStr(Db.lambdaQuery(RoleUser.class).eq(RoleUser::getUserId, id).list()
                .stream().map(RoleUser::getRoleId).toList()));

        sysUserDO.setOrganIdsStr(JSON.toJSONStr(Db.lambdaQuery(UserOrgan.class).eq(UserOrgan::getUserId, id).list()
                .stream().map(UserOrgan::getOrganId).toList()));

        sysUserDO.setDeptIdsStr(JSON.toJSONStr(Db.lambdaQuery(UserDept.class).eq(UserDept::getUserId, id).list()
                .stream().map(UserDept::getDeptId).toList()));

        return sysUserDO;
    }

    /**
     * 功能描述: 获取当前登录用户信息
     *
     * @author wlf 2023/12/4 14:37
     */
    public SysUser getLoginUser() {
        return SpringUtil.getBean(this.getClass()).get(StpUtil.getLoginIdAsLong());
    }

    /**
     * 功能描述: 删除单个
     *
     * @author wlf 2023/9/16 21:08
     */
    @CacheEvict(key = "#id")
    public void del(Long id) {
        checkAdmin(id);
        sysUserRepository.removeById(id);
    }

    /**
     * 重置密码
     */
    public void reset(Long id) {
        sysUserRepository.lambdaUpdate()
                .set(SysUser::getPssswd, Const.md5.digestHex16(defaultPasswd))
                .eq(SysUser::getId, id).update();
    }

    /**
     * 功能描述: 批量删除
     *
     * @author wlf 2023/9/16 21:08
     */
    @Transactional(rollbackFor = Exception.class)
    public void delAll(List<Long> ids) {
        for (Long id : ids) {
            SpringUtil.getBean(this.getClass()).del(id);
        }
    }


    /**
     * 校验是否为Admin用户
     */
    private void checkAdmin(Long id) {
        if (1L == id) {
            throw new ServerExp("Admin用户不可删除");
        }
    }

    /**
     * 功能描述: 添加用户
     *
     * @author wlf 2023/9/16 21:09
     */
    @Transactional(rollbackFor = Exception.class)
    public void add(SysUserDO t) {
        t.setId(IdWorker.getId());
        handleUserExt(t);
        t.setPssswd(Const.md5.digestHex16(defaultPasswd));
        t.setLoginNo(serialService.getSerial(SerialType.LOGIN_NO));
        t.setCreateTime(LocalDateTime.now());
        sysUserRepository.save(BeanUtil.copyProperties(t, SysUser.class));
    }

    /**
     * 功能描述: 更新用户
     *
     * @author wlf 2023/9/16 21:09
     */
    @CacheEvict(key = "#t.id")
    @Transactional(rollbackFor = Exception.class)
    public void update(SysUserDO t) {
        handleUserExt(t);
        sysUserRepository.updateById(BeanUtil.copyProperties(t, SysUser.class));
    }


    /**
     * 功能描述: 处理用户额外信息
     *
     * @author wlf 2025/5/10 23:05
     */
    private void handleUserExt(SysUserDO t) {
        List<Long> roleIds = JSON.parseArray(HtmlUtil.unescape(t.getRoleIdsStr()), Long.class);
        Assert.notEmpty(roleIds, "请至少勾选一个角色信息");
        List<Long> organIds = JSON.parseArray(HtmlUtil.unescape(t.getOrganIdsStr()), Long.class);
        Assert.notEmpty(organIds, "请至少勾选一个机构信息");
        List<Long> deptIds = JSON.parseArray(HtmlUtil.unescape(t.getDeptIdsStr()), Long.class);
        Assert.notEmpty(deptIds, "请至少勾选一个部门信息");
        // 先删除
        Db.lambdaUpdate(RoleUser.class).eq(RoleUser::getUserId, t.getId()).remove();
        Db.lambdaUpdate(UserOrgan.class).eq(UserOrgan::getUserId, t.getId()).remove();
        Db.lambdaUpdate(UserDept.class).eq(UserDept::getUserId, t.getId()).remove();

        for (Long roleId : roleIds) {
            RoleUser roleUser = new RoleUser();
            roleUser.setUserId(t.getId());
            roleUser.setRoleId(roleId);
            Db.save(roleUser);
        }
        for (Long organId : organIds) {
            UserOrgan userOrgan = new UserOrgan();
            userOrgan.setUserId(t.getId());
            userOrgan.setOrganId(organId);
            Db.save(userOrgan);
        }
        for (Long deptId : deptIds) {
            UserDept userDept = new UserDept();
            userDept.setUserId(t.getId());
            userDept.setDeptId(deptId);
            Db.save(userDept);
        }
    }

    /**
     * 填充表单数据
     */
    public Dict formData() {

        TreeNodeConfig tConfig = new TreeNodeConfig();
        // 自定义属性名 都要默认值的
        tConfig.setIdKey("value");
        tConfig.setChildrenKey("children");
        tConfig.setNameKey("name");

        List<Tree<String>> organTree = TreeUtil.build(organService.list(), "0", tConfig,
                (i, tree) -> {
                    tree.setId(i.getId().toString());
                    tree.setParentId(i.getPid().toString());
                    tree.setWeight(i.getSort());
                    tree.setName(i.getName());
                    tree.putExtra("disabled", i.getStatus().equals(BaseStatus.disable.getCode()));
                });
        List<Tree<String>> deptTree = TreeUtil.build(sysDeptService.list(), "0", tConfig,
                (i, tree) -> {
                    tree.setId(i.getId().toString());
                    tree.setParentId(i.getPid().toString());
                    tree.setWeight(i.getSort());
                    tree.setName(i.getName());
                    tree.putExtra("disabled", i.getStatus().equals(BaseStatus.disable.getCode()));
                });
        return Dict.create()
                .set("roleList", sysRoleService.list().stream().map(i -> new XmSelectDTO(i.getId().toString(), i.getName(), i.getStatus().equals(BaseStatus.disable.getCode()), null)))
                .set("organList", organTree)
                .set("deptList", deptTree)
                ;
    }
}
