package com.wlf.admin.system.controller;

import cn.hutool.core.lang.tree.Tree;
import com.wlf.admin.common.model.em.BaseStatus;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.domain.SysOrgan;
import com.wlf.admin.system.service.SysOrganService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

import java.util.List;

/**
 * 机构控制器
 */
@RestController
@RequestMapping("/organ")
@RequiredArgsConstructor
public class OrganController {
    private final SysOrganService organService;

    @GetMapping("/main")
    ModelAndView index() {
        return new ModelAndView("/organ/index");
    }

    @PostMapping("/list")
    AjaxBean list(SysOrgan organ) {
        List<Tree<Long>> list = organService.getList(organ);
        return AjaxBean.okData(list).setCount((long) list.size()).setCode(0);
    }

    @PostMapping("/add")
    AjaxBean add(SysOrgan organ) {
        organService.add(organ);
        return AjaxBean.okMsg();
    }

    @PostMapping("/update")
    AjaxBean update(SysOrgan organ) {
        organService.update(organ);
        return AjaxBean.okMsg();
    }

    @GetMapping("/del")
    AjaxBean del(Long id) {
        organService.del(id);
        return AjaxBean.okMsg();
    }

    /**
     * 添加非根节点菜单
     */
    @GetMapping("/addForm")
    ModelAndView addFormHtml(Long id) {
        ModelAndView view = new ModelAndView("organ/add");
        view.addObject("baseStatusList", BaseStatus.list());
        view.addObject("defaultStatus", BaseStatus.enable.getCode());
        view.addObject("parent", getParent(id));
        view.addObject("organTree", getOrganTreeJsonStr(null));
        return view;
    }

    @GetMapping("/editForm")
    ModelAndView editFormHtml(Long id) {
        ModelAndView view = new ModelAndView("organ/edit");
        view.addObject("baseStatusList", BaseStatus.list());
        SysOrgan organ = organService.get(id);
        view.addObject("parent", getParent(organ.getPid()));
        view.addObject("organ", organ);
        view.addObject("organTree", getOrganTreeJsonStr(id));
        return view;
    }

    /**
     * 功能描述: 机构详情
     *
     * @author wlf 2024/2/1 14:31
     */
    @GetMapping("/infoForm")
    ModelAndView infoFormHtml(Long id) {
        ModelAndView view = new ModelAndView("organ/info");
        SysOrgan organ = organService.get(id);
        organ.setStatusName(BaseStatus.getDesc(organ.getStatus()));
        view.addObject("parent", getParent(organ.getPid()));
        view.addObject("organ", organ);
        view.addObject("listDto", JSON.toJSONStr(organService.infoData(id)));
        return view;
    }


    /**
     * 功能描述: 获取xmSelect下拉选项值
     *
     * @author wlf 2025/5/10 09:29
     */
    private String getOrganTreeJsonStr(Long id) {
        List<SysOrgan> organs = organService.list();
        if (id != null) {
            // 禁用自身，自己的父节点必然不能是自己
            for (SysOrgan sysOrgan : organs) {
                if (sysOrgan.getId().equals(id)) {
                    sysOrgan.setStatus(BaseStatus.disable.getCode());
                }
            }
        }
        // 添加根节点
        SysOrgan rootOrgan = new SysOrgan();
        rootOrgan.setId(0L);
        rootOrgan.setName("根机构");
        rootOrgan.setSort(-1);
        rootOrgan.setStatus(BaseStatus.enable.getCode());
        organs.add(rootOrgan);
        return JSON.toJSONStr(organService.xmSelectTree(organs));
    }

    /**
     * 功能描述: 获取上级机构信息
     *
     * @author wlf 2025/5/10 09:26
     */
    private SysOrgan getParent(Long id) {
        SysOrgan parent;
        if (id == null || id.equals(0L)) {
            parent = new SysOrgan();
            parent.setId(0L);
            parent.setName("根机构");
        } else {
            parent = organService.get(id);
        }
        return parent;
    }
}
