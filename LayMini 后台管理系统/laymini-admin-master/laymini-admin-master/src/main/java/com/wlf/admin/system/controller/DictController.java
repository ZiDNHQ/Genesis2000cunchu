package com.wlf.admin.system.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.wlf.admin.common.model.dto.ParamPage;
import com.wlf.admin.common.model.em.BaseStatus;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.JSON;
import com.wlf.admin.system.domain.SysDict;
import com.wlf.admin.system.domain.SysDictData;
import com.wlf.admin.system.domain.SysMenu;
import com.wlf.admin.system.model.SysDictDataDO;
import com.wlf.admin.system.service.SysDictService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

/**
 * 字典数据
 *
 * @author wlf 2025/6/13 22:58
 */
@RestController
@RequestMapping("/dict")
public class DictController {
    @Resource
    private SysDictService sysDictService;


    /**
     * 功能描述: 主页面
     *
     * @author wlf 2023/9/15 23:06
     */
    @GetMapping("/main")
    ModelAndView index() {
        ModelAndView view = new ModelAndView("/dict/index");

        return view;
    }

    /**
     * 功能描述: 列表数据
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/list")
    AjaxBean list(SysDict param, ParamPage paramPage) {
        Page<SysDict> list = sysDictService.getList(param, paramPage);
        return AjaxBean.okPage(list);
    }

    /**
     * 功能描述: 添加操作
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/add")
    AjaxBean add(SysDict param) {
        sysDictService.save(param);
        return AjaxBean.okMsg();
    }

    /**
     * 功能描述: 编辑具体操作
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/update")
    AjaxBean update(SysDict param) {
        sysDictService.update(param);
        return AjaxBean.okMsg();
    }

    /**
     * 功能描述: 删除表单
     *
     * @author wlf 2023/9/15 23:06
     */
    @GetMapping("/del")
    AjaxBean del(Long id) {
        sysDictService.deleteById(id);
        return AjaxBean.okMsg();
    }

    /**
     * 多删
     *
     */
    @PostMapping("/delAll")
    AjaxBean delAll(String ids) {
        JSON.parseArray(ids, Long.class).forEach(id -> {
            sysDictService.deleteById(id);
        });
        return AjaxBean.okMsg();
    }


    /**
     * 功能描述: 列表数据
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/listData")
    AjaxBean listData(SysDictDataDO param, ParamPage paramPage) {
        return sysDictService.getDataList(param, paramPage);
    }

    /**
     * 功能描述: 添加操作
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/addData")
    AjaxBean addData(SysDictData param) {
        sysDictService.saveData(param);
        return AjaxBean.okMsg();
    }

    /**
     * 功能描述: 编辑具体操作
     *
     * @author wlf 2023/9/15 23:05
     */
    @PostMapping("/updateData")
    AjaxBean updateData(SysDictData param) {
        sysDictService.updateData(param);
        return AjaxBean.okMsg();
    }

    /**
     * 功能描述: 删除表单
     *
     * @author wlf 2023/9/15 23:06
     */
    @GetMapping("/delData")
    AjaxBean delData(Long id) {
        sysDictService.deleteDataById(id);
        return AjaxBean.okMsg();
    }

    /**
     * 多删
     *
     */
    @PostMapping("/delDataAll")
    AjaxBean delDataAll(String ids) {
        JSON.parseArray(ids, Long.class).forEach(id -> {
            sysDictService.deleteDataById(id);
        });
        return AjaxBean.okMsg();
    }

    /**
     * 添加非根节点菜单
     */
    @GetMapping("/addForm")
    ModelAndView addFormHtml() {
        ModelAndView view = new ModelAndView("dict/add");
        view.addObject("baseStatusList", BaseStatus.list());
        view.addObject("defaultStatus", BaseStatus.enable.getCode());
        return view;
    }

    /**
     * 功能描述: 编辑表单
     *
     * @author wlf 2023/9/15 23:05
     */
    @GetMapping("/editForm")
    ModelAndView editFormHtml(Long id) {
        ModelAndView view = new ModelAndView("dict/edit");
        view.addObject("baseStatusList", BaseStatus.list());
        view.addObject("dict", sysDictService.getById(id));
        return view;
    }

    /**
     * 添加非根节点菜单
     */
    @GetMapping("/addDataForm")
    ModelAndView addDataFormHtml(Long dictId) {
        ModelAndView view = new ModelAndView("dict/addData");
        SysDict sysDict = sysDictService.getById(dictId);
        view.addObject("sysDict", sysDict);
        view.addObject("baseStatusList", BaseStatus.list());
        view.addObject("defaultStatus", BaseStatus.enable.getCode());
        return view;
    }

    /**
     * 功能描述: 编辑表单
     *
     * @author wlf 2023/9/15 23:05
     */
    @GetMapping("/editDataForm")
    ModelAndView editDataFormHtml(Long id) {
        ModelAndView view = new ModelAndView("dict/editData");
        view.addObject("baseStatusList", BaseStatus.list());
        SysDictData sysDictData = sysDictService.getDataById(id);
        view.addObject("sysDictData", sysDictData);
        SysDict sysDict = sysDictService.getById(sysDictData.getDictId());
        view.addObject("sysDict", sysDict);
        view.addObject("baseStatusList", BaseStatus.list());
        return view;
    }
}
