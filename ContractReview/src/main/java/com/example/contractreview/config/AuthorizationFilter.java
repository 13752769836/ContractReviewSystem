package com.example.contractreview.config;

import com.example.contractreview.utils.AuthContext;
import com.example.contractreview.utils.TokenUtils;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 认证信息过滤器
 * 从请求头获取 Authorization 并解析用户信息写入 AuthContext，
 * 业务层可直接通过 AuthContext 获取，无需在接口参数中重复传递请求头。
 */
@Slf4j
@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
@RequiredArgsConstructor
public class AuthorizationFilter extends org.springframework.web.filter.OncePerRequestFilter {

    private final TokenUtils tokenUtils;

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        try {
            String authorization = request.getHeader("Authorization");

            // 如果 Header 中没有 Authorization，尝试从 query parameter 获取（用于 SSE）
            if (!StringUtils.hasText(authorization)) {
                String tokenParam = request.getParameter("token");
                if (StringUtils.hasText(tokenParam)) {
                    authorization = "Bearer " + tokenParam;
                }
            }

            if (StringUtils.hasText(authorization)) {
                AuthContext.set(
                        authorization,
                        tokenUtils.getUserId(authorization),
                        tokenUtils.getUsername(authorization),
                        tokenUtils.getRole(authorization));
            }

            filterChain.doFilter(request, response);
        } finally {
            AuthContext.clear();
        }
    }
}
