package com.shopping.filter;

import java.io.IOException;
import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.*;

@WebFilter("/cart")
public class CheckLoginFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // 初始化
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);

        // 检查用户是否登录
        if (session == null || session.getAttribute("user") == null) {
            // 保存原始请求URL，登录后可以跳转回来
            String requestURI = httpRequest.getRequestURI();
            String queryString = httpRequest.getQueryString();
            String redirectUrl = requestURI;

            if (queryString != null) {
                redirectUrl += "?" + queryString;
            }

            // 重定向到登录页面
            httpResponse.sendRedirect("login.jsp?redirect=" +
                    java.net.URLEncoder.encode(redirectUrl, "UTF-8"));
            return;
        }

        // 用户已登录，继续处理请求
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // 清理
    }
}