package com.shopping.filter;

import java.io.IOException;
import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.*;

@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // 初始化代码
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);

        String requestURI = httpRequest.getRequestURI();

        // 需要登录才能访问的页面
        String[] protectedPages = {
                "/cart.jsp", "/checkout.jsp", "/order-confirm.jsp", "/user-profile.jsp"
        };

        boolean isProtectedPage = false;
        for (String page : protectedPages) {
            if (requestURI.endsWith(page)) {
                isProtectedPage = true;
                break;
            }
        }

        // 检查用户是否已登录
        boolean isLoggedIn = (session != null && session.getAttribute("user") != null);

        // 如果是受保护的页面且用户未登录，重定向到登录页面
        if (isProtectedPage && !isLoggedIn) {
            // 保存原始请求URL，登录后可以跳转回来
            String redirectUrl = httpRequest.getRequestURI();
            if (httpRequest.getQueryString() != null) {
                redirectUrl += "?" + httpRequest.getQueryString();
            }

            httpResponse.sendRedirect("login.jsp?redirect=" +
                    java.net.URLEncoder.encode(redirectUrl, "UTF-8"));
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // 清理代码
    }
}