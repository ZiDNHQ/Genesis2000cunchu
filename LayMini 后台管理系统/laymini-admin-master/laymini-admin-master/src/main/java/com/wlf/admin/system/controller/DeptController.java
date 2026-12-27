package com.wlf.admin.system.controller;

import cn.hutool.core.lang.tree.Tree;
import com.wlf.admin.common.model.em.BaseStatus;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.domain.SysDept;
import com.wlf.admin.system.service.SysDeptService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

import java.util.List;

/**
 * 部门控制器
 */
@RestController
@RequestMapping("/dept")
@RequiredArgsConstructor
public class DeptController {
    private final SysDeptService deptService;

    @GetMapping("/main")
    ModelAndView index() {
        return new ModelAndView("/dept/index");
    }

    @PostMapping("/list")
    AjaxBean list(SysDept dept) {
        List<Tree<Long>> list = deptService.getList(dept);
        return AjaxBean.okData(list).setCount((long) list.size()).setCode(0);
    }

    @PostMapping("/add")
    AjaxBean add(SysDept dept) {
        return AjaxBean.okData(deptService.add(dept));
    }

    @PostMapping("/update")
    AjaxBean update(SysDept dept) {
        deptService.update(dept);
        return AjaxBean.okMsg();
    }

    @GetMapping("/del")
    AjaxBean del(Long id) {
        deptService.del(id);
        return AjaxBean.okMsg();
    }

    /**
     * 添加非根节点菜单
     */
    @GetMapping("/addForm")
    ModelAndView addFormHtml(Long id) {
        ModelAndView view = new ModelAndView("dept/add");
        view.addObject("baseStatusList", BaseStatus.list());
        view.addObject("defaultStatus", BaseStatus.enable.getCode());
        view.addObject("parent", getParent(id));
        view.addObject("deptTree", getDeptTreeJsonStr(null));
        return view;
    }

    @GetMapping("/editForm")
    ModelAndView editFormHtml(Long id) {
        ModelAndView view = new ModelAndView("dept/edit");
        view.addObject("baseStatusList", BaseStatus.list());
        SysDept dept = deptService.get(id);
        view.addObject("parent", getParent(dept.getPid()));
        view.addObject("dept", dept);
        view.addObject("deptTree", getDeptTreeJsonStr(id));
        return view;
    }

    /**
     * 功能描述: 部门详情
     *
     * @author wlf 2024/2/1 14:31
     */
    @GetMapping("/infoForm")
    ModelAndView infoFormHtml(Long id) {
        ModelAndView view = new ModelAndView("dept/info");
        SysDept dept = deptService.get(id);
        dept.setStatusName(BaseStatus.getDesc(dept.getStatus()));
        view.addObject("parent", getParent(dept.getPid()));
        view.addObject("dept", dept);
        view.addObject("listDto", JSON.toJSONStr(deptService.infoData(id)));
        return view;
    }


    /**
     * 功能描述: 获取xmSelect下拉选项值
     *
     * @author wlf 2025/5/10 09:29
     */
    private String getDeptTreeJsonStr(Long id) {
        List<SysDept> depts = deptService.list();
        if (id != null) {
            // 禁用自身，自己的父节点必然不能是自己
            for (SysDept sysdept : depts) {
                if (sysdept.getId().equals(id)) {
                    sysdept.setStatus(BaseStatus.disable.getCode());
                }
            }
        }
        // 添加根节点
        SysDept rootDept = new SysDept();
        rootDept.setId(0L);
        rootDept.setName("根部门");
        rootDept.setSort(-1);
        rootDept.setStatus(BaseStatus.enable.getCode());
        depts.add(rootDept);
        return JSON.toJSONStr(deptService.xmSelectTree(depts));
    }

    /**
     * 功能描述: 获取上级部门信息
     *
     * @author wlf 2025/5/10 09:26
     */
    private SysDept getParent(Long id) {
        SysDept parent;
        if (id == null || id.equals(0L)) {
            parent = new SysDept();
            parent.setId(0L);
            parent.setName("根部门");
        } else {
            parent = deptService.get(id);
        }
        return parent;
    }
}
