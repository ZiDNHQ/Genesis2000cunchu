package com.wlf.admin.module.pay.controller;


import com.wlf.admin.common.model.dto.ParamPage;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.module.pay.domain.PayOrder;
import com.wlf.admin.module.pay.service.PayOrderService;
import com.wlf.admin.system.repository.SysUserRepository;
import com.wlf.admin.system.service.SysOrganService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.ModelAndView;

@RestController
@RequestMapping("/pay")
public class PayController {
    @Resource
    private PayOrderService orderService;
    @Resource
    private SysOrganService organService;
    @Resource
    private SysUserRepository sysUserRepository;

    @GetMapping("/main")
    ModelAndView indexHtml() {
        ModelAndView view = new ModelAndView("module/pay/index");
        view.addObject("organTree", organService.getTreeByLoginUserJsonStr());
        view.addObject("userList", sysUserRepository.list());
        return view;
    }
    @GetMapping("/editForm")
    ModelAndView editForm() {
        throw new RuntimeException("页面错误");
    }

    @PostMapping("/list")
    AjaxBean list(PayOrder order, ParamPage paramPage) {
        return orderService.getList(order, paramPage);
    }
}
