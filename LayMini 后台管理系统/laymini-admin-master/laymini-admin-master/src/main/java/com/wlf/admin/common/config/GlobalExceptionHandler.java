package com.wlf.admin.common.config;

import cn.dev33.satoken.context.SaHolder;
import cn.dev33.satoken.exception.DisableServiceException;
import cn.dev33.satoken.exception.NotLoginException;
import cn.dev33.satoken.exception.NotPermissionException;
import cn.dev33.satoken.exception.NotRoleException;
import cn.hutool.core.util.StrUtil;
import com.wlf.admin.common.util.AjaxBean;
import com.wlf.admin.common.util.CacheContext;
import com.wlf.admin.common.util.ServerExp;
import com.wlf.admin.common.util.ServletUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.BindingResult;
import org.springframework.validation.FieldError;
import org.springframework.validation.ObjectError;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.servlet.NoHandlerFoundException;

import java.util.List;

/**
 * 全局异常捕获
 * 顺序不可写错，接口越高地拦截，就越排在最后
 */
@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler {

    /**
     * 自定义异常
     */
    @ExceptionHandler(ServerExp.class)
    AjaxBean handlerAjaxError(ServerExp e) {
        log.error("自定义异常", e);
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/" + e.getCode());
            return null;
        }
        return AjaxBean.getError(e.getMessage());
    }

    @ExceptionHandler(NotLoginException.class)
    AjaxBean handlerNotLoginException(NotLoginException e) {
        // 如果是未登录异常
        log.error("未登录异常", e);
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/login");
            return null;
        }
        return AjaxBean.getNotLogin();
    }

    @ExceptionHandler(NotRoleException.class)
    AjaxBean handlerNotRoleException(NotRoleException e) {
        log.error("角色异常", e);
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/403");
            return null;
        }
        return AjaxBean.getNotJur(e.getMessage());
    }

    @ExceptionHandler(NotPermissionException.class)
    AjaxBean handlerNotPermissionException(NotPermissionException e) {
        // 如果是权限异常
        log.error("权限异常: {}", e.getMessage(), e);
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/403");
            return null;
        }
        return AjaxBean.getNotJur(e.getMessage());
    }

    @ExceptionHandler(DisableServiceException.class)
    AjaxBean handlerDisableLoginException(DisableServiceException e) {
        // 如果是被封禁异常
        log.error("封禁异常", e);
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/403");
            return null;
        }
        return AjaxBean.getError(e.getMessage());
    }


    @ExceptionHandler(NoHandlerFoundException.class)
    AjaxBean handlerNotPermissionException(NoHandlerFoundException e) {
        log.error("未找到对应路由: {}", e.getMessage(), e);
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/404");
            return null;
        }
        return AjaxBean.getNotJur(e.getMessage());
    }


    /**
     * 校验错误拦截处理
     *
     * @param e 错误信息集合
     * @return 错误信息
     */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    AjaxBean validationBodyException(MethodArgumentNotValidException e) {
        //对校验错误信息进行封装，并输出到日志
        BindingResult result = e.getBindingResult();
        StringBuilder errorMessage = new StringBuilder();
        if (result.hasErrors()) {
            List<ObjectError> errors = result.getAllErrors();
            errors.forEach(p -> {
                FieldError fieldError = (FieldError) p;
                log.error("数据校验错误 : object{{}},field{{}},errorMessage{{}}", fieldError.getObjectName(), fieldError.getField(), fieldError.getDefaultMessage());
                errorMessage.append(fieldError.getDefaultMessage()).append("; ");
            });
        }
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", errorMessage.toString());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/500");
            return null;
        }
        return AjaxBean.getError(errorMessage.toString());
    }

    /**
     * 请求方式不支持
     */
    @ExceptionHandler({HttpRequestMethodNotSupportedException.class})
    AjaxBean handleException(HttpRequestMethodNotSupportedException e) {
        log.error("请求方式不支持: {}", e.getMessage(), e);
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/500");
            return null;
        }
        return AjaxBean.getError(":传入请求错误不支持" + e.getMethod() + "'请求");
    }

    /**
     * 请求的数据格式错误的处理
     */
    @ExceptionHandler(HttpMessageNotReadableException.class)
    AjaxBean handleException(HttpMessageNotReadableException e) {
        log.error("请求的数据格式错误的处理: {}", e.getMessage(), e);
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/500");
            return null;
        }
        return AjaxBean.getError("传入数据格式错误");
    }

    /**
     * 通用异常
     */
    @ExceptionHandler(RuntimeException.class)
    AjaxBean handlerRuntimeException(RuntimeException e) {
        log.error("通用异常: {}", e.getMessage(), e);
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/500");
            return null;
        }
        return AjaxBean.getError(StrUtil.format("通用异常: {}", e.getMessage()));
    }

    /**
     * 顶级异常
     */
    @ExceptionHandler(Exception.class)
    AjaxBean handlerException(Exception e) {
        log.error("顶级异常: {}", e.getMessage(), e);
        // 非Ajax
        if (!SaHolder.getRequest().isAjax()) {
            CacheContext.setVal("error", e.getMessage());
            SaHolder.getResponse().redirect(ServletUtil.getRequest().getContextPath() + "/error/500");
            return null;
        }
        return AjaxBean.getError(StrUtil.format("顶级异常: {}", e.getMessage()));
    }

}
