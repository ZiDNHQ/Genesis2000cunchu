package com.wlf.admin.system.controller;

import cn.hutool.core.collection.ListUtil;
import cn.hutool.core.lang.tree.Tree;
import com.wlf.admin.common.model.em.BaseStatus;
import com.wlf.admin.common.model.em.MenuType;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.domain.SysMenu;
import com.wlf.admin.system.service.SysMenuService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

import java.util.List;

@RestController
@RequestMapping("/menu")
public class MenuController {
    @Resource
    SysMenuService menuService;


    /**
     * 功能描述: 主页面
     *
     * @author wlf 2023/9/15 23:06
     */
    @GetMapping("/main")
    ModelAndView index() {
        ModelAndView view = new ModelAndView("/menu/index");
        view.addObject("menuTypeList", ListUtil.of(MenuType.values()));
        return view;
    }

    /**
     * 功能描述: 列表数据
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/list")
    AjaxBean list(SysMenu menu) {
        List<Tree<Long>> list = menuService.getList(menu);
        return AjaxBean.okData(list).setCount((long) list.size()).setCode(0);
    }

    /**
     * 功能描述: 添加操作
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/add")
    AjaxBean add(SysMenu menu) {
        menuService.add(menu);
        return AjaxBean.okMsg();
    }

    /**
     * 功能描述: 编辑具体操作
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/update")
    AjaxBean update(SysMenu menu) {
        menuService.update(menu);
        return AjaxBean.okMsg();
    }

    /**
     * 功能描述: 删除表单
     *
     * @author wlf 2023/9/15 23:06
     */
    @GetMapping("/del")
    AjaxBean del(Long id) {
        menuService.del(id);
        return AjaxBean.okMsg();
    }

    /**
     * 添加非根节点菜单
     */
    @GetMapping("/addForm")
    ModelAndView addFormHtml(Long id) {
        ModelAndView view = new ModelAndView("menu/add");
        SysMenu parent = getParent(id);
        view.addObject("parent", parent);
        view.addObject("menuType", MenuType.none.name().equals(parent.getType()) ? MenuType.none.name() : MenuType.menu.name());
        view.addObject("menuTypeList", ListUtil.of(MenuType.values()));
        view.addObject("menuTree", getMenuTreeJsonStr(null));
        return view;
    }

    /**
     * 功能描述: 编辑表单
     *
     * @author wlf 2023/9/15 23:05
     */
    @GetMapping("/editForm")
    ModelAndView editFormHtml(Long id) {
        ModelAndView view = new ModelAndView("menu/edit");
        SysMenu menu = menuService.get(id);
        view.addObject("parent", getParent(menu.getPid()));
        view.addObject("menu", menu);
        view.addObject("menuTypeList", ListUtil.of(MenuType.values()));
        view.addObject("menuTree", getMenuTreeJsonStr(id));
        return view;
    }


    /**
     * 功能描述: 获取xmSelect下拉选项值
     *
     * @author wlf 2025/5/10 09:29
     */
    private String getMenuTreeJsonStr(Long id) {
        List<SysMenu> menus = menuService.list();
        if (id != null) {
            // 禁用自身，自己的父节点必然不能是自己
            for (SysMenu menu : menus) {
                if (menu.getId().equals(id)) {
                    menu.setStatus(BaseStatus.disable.getCode());
                }
            }
        }
        // 添加根节点
        SysMenu rootMenu = new SysMenu();
        rootMenu.setId(0L);
        rootMenu.setName("根菜单");
        rootMenu.setSort(-1);
        rootMenu.setStatus(BaseStatus.enable.getCode());
        menus.add(rootMenu);
        return JSON.toJSONStr(menuService.xmSelectTree(menus));
    }

    /**
     * 功能描述: 获取上级部门信息
     *
     * @author wlf 2025/5/10 09:26
     */
    private SysMenu getParent(Long id) {
        SysMenu parent;
        if (id == null || id.equals(0L)) {
            parent = new SysMenu();
            parent.setId(0L);
            parent.setName("根菜单");
        } else {
            parent = menuService.get(id);
        }
        return parent;
    }

}
