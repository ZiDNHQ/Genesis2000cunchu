package com.wlf.admin.system.controller;

import cn.hutool.http.HtmlUtil;
import com.wlf.admin.common.model.dto.ParamPage;
import com.wlf.admin.common.model.em.UserStatus;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.model.SysUserDO;
import com.wlf.admin.system.service.SysUserService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

@RestController
@RequestMapping("/user")
public class UserController {
    // 默认密码
    final String defaultPasswd = "000000";

    @Resource
    private SysUserService userService;

    @GetMapping("/main")
    ModelAndView indexHtml() {
        return new ModelAndView("user/index");
    }

    @PostMapping("/list")
    AjaxBean list(SysUserDO user, ParamPage paramPage) {
        return userService.getList(user, paramPage);
    }

    @PostMapping("/add")
    AjaxBean add(SysUserDO user) {
        userService.add(user);
        return AjaxBean.okMsg();
    }

    @GetMapping("/addForm")
    ModelAndView addFormHtml() {
        ModelAndView view = new ModelAndView("user/add");
        view.addObject("userStatusList", UserStatus.list());
        view.addObject("userStatus", UserStatus.enable.getCode());
        view.addObject("formData", JSON.toJSONStr(userService.formData()));
        return view;
    }

    @GetMapping("/editForm")
    ModelAndView editFormHtml(Long id) {
        ModelAndView view = new ModelAndView("user/edit");
        view.addObject("userStatusList", UserStatus.list());
        view.addObject("user", userService.get(id));
        view.addObject("formData", JSON.toJSONStr(userService.formData()));
        return view;
    }


    @PostMapping("/update")
    AjaxBean update(SysUserDO user) {
        userService.update(user);
        return AjaxBean.okMsg();
    }

    @GetMapping("/del")
    AjaxBean del(Long id) {
        userService.del(id);
        return AjaxBean.okMsg();
    }

    @PostMapping("/delAll")
    AjaxBean delAll(String ids) {
        userService.delAll(JSON.parseArray(HtmlUtil.unescape(ids), Long.class));
        return AjaxBean.okMsg();
    }

    @GetMapping("/reset")
    AjaxBean reset(Long id) {
        userService.reset(id);
        return AjaxBean.okMsg("密码重置成功,初始密码为:" + defaultPasswd);
    }
}
