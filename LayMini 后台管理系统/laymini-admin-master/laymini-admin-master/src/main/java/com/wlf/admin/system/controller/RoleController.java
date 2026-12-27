package com.wlf.admin.system.controller;

import cn.hutool.http.HtmlUtil;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.wlf.admin.common.model.em.BaseStatus;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.domain.SysRole;
import com.wlf.admin.common.model.dto.ParamPage;
import com.wlf.admin.system.service.SysMenuService;
import com.wlf.admin.system.service.SysRoleService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

import jakarta.annotation.Resource;

import java.util.List;

@RestController
@RequestMapping("/role")
public class RoleController {
    @Resource
    private SysMenuService menuService;
    @Resource
    private SysRoleService roleService;


    @GetMapping("/main")
    ModelAndView indexHtml() {
        ModelAndView view = new ModelAndView("role/index");
        view.addObject("menuTree", JSON.toJSONStr(menuService.menuTree()));
        return view;
    }


    @PostMapping("/list")
    AjaxBean list(SysRole role, ParamPage paramPage) {
        Page<SysRole> list = roleService.getList(role, paramPage);
        return AjaxBean.okPage(list);
    }

    @PostMapping("/add")
    AjaxBean add(SysRole role) {
        roleService.add(role);
        return AjaxBean.okMsg();
    }

    @GetMapping("/addForm")
    ModelAndView addFormHtml() {
        ModelAndView view = new ModelAndView("role/add");
        view.addObject("baseStatusList", BaseStatus.list());
        view.addObject("defaultStatus", BaseStatus.enable.getCode());
        view.addObject("defaultHomePath", "home");
        return view;
    }

    @GetMapping("/editForm")
    ModelAndView editFormHtml(Long id) {
        ModelAndView view = new ModelAndView("role/edit");
        view.addObject("baseStatusList", BaseStatus.list());
        view.addObject("role", roleService.get(id));
        return view;
    }

    @GetMapping("/getMenuIdById")
    AjaxBean getMenuIdById(Long id) {
        List<Long> menuIds = roleService.getMenuIdById(id);
        return AjaxBean.okData(menuIds);
    }

    @PostMapping("/saveRoleMenu")
    AjaxBean saveRoleMenu(Long roleId, String menuIds) {
        roleService.saveRoleMenu(roleId, JSON.parseArray(HtmlUtil.unescape(menuIds), Long.class));
        return AjaxBean.okMsg();
    }

    @PostMapping("/update")
    AjaxBean update(SysRole role) {
        roleService.update(role);
        return AjaxBean.okMsg();
    }

    @GetMapping("/del")
    AjaxBean del(Long id) {
        roleService.del(id);
        return AjaxBean.okMsg();
    }
}
