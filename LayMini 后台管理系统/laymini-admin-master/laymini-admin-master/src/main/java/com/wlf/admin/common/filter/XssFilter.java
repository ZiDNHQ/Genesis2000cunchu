package com.wlf.admin.common.filter;


import cn.hutool.core.text.AntPathMatcher;
import com.wlf.admin.common.xss.XssRequestWrapper;
import com.wlf.admin.common.config.XssConfig;
import jakarta.annotation.Resource;
import lombok.NonNull;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.Ordered;
import org.springframework.stereotype.Service;
import org.springframework.web.filter.OncePerRequestFilter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;


/**
 * @author YSJ
 */
@Slf4j
@Service
public class XssFilter extends OncePerRequestFilter implements Ordered {

    @Resource
    private XssConfig xssConfig;

    /**
     * Xss过滤器 排序
     */
    @Override
    public int getOrder() {
        return -104;
    }

    /**
     * 返回true则不经过此过滤器
     */
    @Override
    protected boolean shouldNotFilter(@NonNull HttpServletRequest request) throws ServletException {
        // 如果为禁用xss,则不经过此过滤器。
        if (!xssConfig.getEnabled()) {
            return true;
        }
        String servletPath = request.getServletPath();
        // 排除过滤器
        AntPathMatcher pathMatcher = new AntPathMatcher();
        for (String excludePath : xssConfig.getExcludes()) {
            if (pathMatcher.match(excludePath, servletPath)) {
                return true;
            }
        }
        return super.shouldNotFilter(request);
    }

    @Override
    protected void doFilterInternal(@NonNull HttpServletRequest request, @NonNull HttpServletResponse response, FilterChain filterChain) throws ServletException, IOException {
        filterChain.doFilter(new XssRequestWrapper(request), response);
    }
}