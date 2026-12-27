package com.wlf.admin.system.service;

import cloud.tianai.captcha.application.ImageCaptchaApplication;
import cloud.tianai.captcha.spring.plugins.secondary.SecondaryVerificationApplication;
import cn.dev33.satoken.stp.StpUtil;
import cn.dev33.satoken.stp.parameter.SaLoginParameter;
import cn.hutool.core.collection.CollUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.crypto.digest.MD5;
import cn.hutool.extra.spring.SpringUtil;
import com.wlf.admin.common.config.SysConfig;
import com.wlf.admin.common.model.dto.CacheKey;
import com.wlf.admin.common.model.dto.Const;
import com.wlf.admin.common.model.dto.LayuiMiniDTO;
import com.wlf.admin.common.model.em.LoginDevice;
import com.wlf.admin.common.model.em.UserStatus;
import com.wlf.admin.common.util.ServerExp;
import com.wlf.admin.common.util.UserContext;
import com.wlf.admin.system.domain.SysMenu;
import com.wlf.admin.system.domain.SysRole;
import com.wlf.admin.system.domain.SysUser;
import com.wlf.admin.system.repository.SysUserRepository;
import jakarta.annotation.Resource;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.cache.Cache;
import org.springframework.cache.CacheManager;
import org.springframework.cache.jcache.JCacheCacheManager;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Slf4j

@Service
public class IndexService {
    @Resource
    private SysUserService sysUserService;
    @Resource
    private SysUserRepository sysUserRepository;
    @Resource
    private SysConfig sysConfig;
    @Resource
    private ImageCaptchaApplication imageCaptchaApplication;
    @Autowired
    private SysRoleService sysRoleService;
    @Autowired
    private SysMenuService sysMenuService;

    /**
     * 功能描述: 前端框架初始化需要的数据
     *
     * @author wlf 2023/9/13 10:28
     */
    public LayuiMiniDTO init() {
        List<String> roleList = StpUtil.getRoleList();
        List<SysRole> sysRoles = roleList.stream().map((i) -> sysRoleService.get(Long.valueOf(i))).toList();
        List<SysMenu> sysMenus = new ArrayList<>();
        if (UserContext.isAdmin()) {
            sysMenus = sysMenuService.list();
        } else {
            if (CollUtil.isNotEmpty(sysRoles)) {
                List<SysMenu> finalSysMenus = sysMenus;
                sysRoles.forEach(sysRole -> {
                    if (CollUtil.isNotEmpty(sysRole.getSysMenus())) {
                        finalSysMenus.addAll(sysRole.getSysMenus());
                    }
                });
            }
        }
        // 多个角色选第一个角色中的主页路径
        LayuiMiniDTO.HomeInfo homeInfo = new LayuiMiniDTO.HomeInfo();
        homeInfo.setHref(sysRoles.get(0).getHomePath());
        LayuiMiniDTO.LogoInfo logoInfo = new LayuiMiniDTO.LogoInfo();
        logoInfo.setTitle(sysConfig.getSysName()); // Logo名称
        logoInfo.setImage("static/images/logo.png"); // Logo图标
        return LayuiMiniDTO.handleMenu(sysMenus, homeInfo, logoInfo);
    }

    /**
     * 功能描述: 登录请求
     *
     * @author wlf 2023/9/13 10:27
     */
    public void login(String uname, String passwd, boolean remember, String cid) {
        if (sysConfig.getOpenCaptcha()) {
            if (StrUtil.isBlank(cid)) {
                throw new ServerExp("参数不全, 登陆失败");
            }
            // 如果开启了二次验证
            if (imageCaptchaApplication instanceof SecondaryVerificationApplication) {
                boolean verification = ((SecondaryVerificationApplication) imageCaptchaApplication)
                        .secondaryVerification(cid);
                if (!verification) {
                    throw new ServerExp("请校验验证码!");
                }
            }
        }
        if (StrUtil.hasBlank(uname, passwd)) {
            throw new ServerExp("参数不全, 登陆失败");
        }
        // 判断用户是否存在
        SysUser sysUser = sysUserRepository.lambdaQuery().eq(SysUser::getLoginNo, uname).one();
        if (sysUser == null) {
            throw new ServerExp("用户名或密码不正确,登陆失败");
        }
        String s = MD5.create().digestHex16(passwd);
        if (!s.equals(sysUser.getPssswd())) {
            throw new ServerExp("用户名或密码不正确,登陆失败");
        }
        if (UserStatus.disable.name().equals(sysUser.getStatus())) {
            throw new ServerExp("用户已失效,登陆失败");
        }
        SaLoginParameter loginModel = new SaLoginParameter();
        loginModel.setDeviceType(LoginDevice.PC.name());
        loginModel.setIsLastingCookie(remember);
        StpUtil.login(sysUser.getId(), loginModel);
    }

    /**
     * 功能描述: 修改密码
     *
     * @author wlf 2023/9/13 10:36
     */
    public void userPass(String pass1, String pass2, String pass3) {
        SysUser sysUser = sysUserService.getLoginUser();
        if (!Const.md5.digestHex16(pass1).equals(sysUser.getPssswd())) {
            throw new ServerExp("原始密码输入错误，修改失败");
        }
        if (!pass2.equals(pass3)) {
            throw new ServerExp("两次密码输入不一致，请重新输入");
        }
        boolean update = sysUserRepository.lambdaUpdate()
                .set(SysUser::getPssswd, Const.md5.digestHex16(pass2))
                .eq(SysUser::getId, sysUser.getId()).update();
        if (update) {
            // 修改密码过后退出登录
            StpUtil.logout(sysUser.getId(), LoginDevice.PC.name());
        }
    }


    /**
     * 功能描述: 清除所有缓存
     *
     * @author wlf 2023/9/13 14:07
     */
    public void cleanCache() {
        CacheManager cacheManager = SpringUtil.getBean(CacheManager.class);
        CacheKey.cacheNames.forEach(cacheName -> {
            Cache cache = cacheManager.getCache(cacheName);
            if (cache != null) {
                cache.invalidate();
            }
        });
    }
}
