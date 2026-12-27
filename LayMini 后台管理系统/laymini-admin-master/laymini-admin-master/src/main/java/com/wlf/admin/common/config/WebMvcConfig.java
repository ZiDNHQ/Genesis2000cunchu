package com.wlf.admin.common.config;

import cn.dev33.satoken.context.SaHolder;
import cn.dev33.satoken.error.SaErrorCode;
import cn.dev33.satoken.exception.NotPermissionException;
import cn.dev33.satoken.interceptor.SaInterceptor;
import cn.dev33.satoken.router.SaRouter;
import cn.dev33.satoken.router.SaRouterStaff;
import cn.dev33.satoken.stp.StpUtil;
import cn.hutool.core.collection.ListUtil;
import cn.hutool.core.util.RandomUtil;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.extension.toolkit.Db;
import com.wlf.admin.common.model.em.MenuType;
import com.wlf.admin.system.domain.SysMenu;
import org.slf4j.Logger;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.List;

/**
 * springMVC配置类
 */
@Configuration
public class WebMvcConfig implements WebMvcConfigurer {
    private static final Logger log = org.slf4j.LoggerFactory.getLogger(WebMvcConfig.class);

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // 注册 Sa-Token 拦截器，定义详细认证规则
        registry.addInterceptor(getSaInterceptor()).addPathPatterns("/**");
    }

    // sa-token过滤器
    private SaInterceptor getSaInterceptor() {
        // 不需要登录便可以访问的接口
        final List<String> loginNotUrl
                = ListUtil.of("/login", "/logout", "/static/**", "/error/**", "/captcha", "/captchaCheck", "/test/**");

        return new SaInterceptor(handler -> {
            String requestPath = SaHolder.getRequest().getRequestPath();
            SaRouterStaff baseRouter = SaRouter.match("/**")    // 拦截的 path 列表，可以写多个 */
                    // 登陆鉴权校验忽略url
                    .notMatch(loginNotUrl);
            // 登陆校验
            baseRouter
                    .check(r -> log.debug("登录校验requestPath={}", requestPath))
                    .check(r -> StpUtil.checkLogin())
                    .check(r -> {
                        String path;
                        if (requestPath.equals("/")) {
                            path = requestPath;
                        } else {
                            path = StrUtil.subSuf(requestPath, 1);
                        }
                        log.debug("权限校验path={}", path);
                        SysMenu sysMenu = Db.lambdaQuery(SysMenu.class).eq(SysMenu::getUrl, path).one();
                        if (sysMenu == null) { //  如果菜单表中未定义此url的信息，
                            // 先新增该菜单
                            saveMenu(path);
                            //再返回无权限
                            throw new NotPermissionException("未定义url:" + path + "对应菜单数据,请维护", StpUtil.getLoginType()).setCode(SaErrorCode.CODE_11051);
                        }
                        // 定义过后则判断当前登陆用户是否存在此权限
                        StpUtil.checkPermission(sysMenu.getAuth());
                    });
        });
    }

    /**
     * 新增菜单数据
     *
     * @author wlf 2025/6/8 08:43
     */
    private void saveMenu(String path) {
        SysMenu menu = new SysMenu();
        menu.setType(MenuType.none.name());
        menu.setUrl(path);
        menu.setAuth(path.replace("/", ":"));
        menu.setName(RandomUtil.randomString(5));
        menu.setPid(0L);
        menu.setTarget("_self");
        menu.setSort(0);
        Db.save(menu);
    }
}

