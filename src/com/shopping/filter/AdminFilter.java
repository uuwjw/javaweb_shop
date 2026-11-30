package com.shopping.filter;

import com.shopping.util.AdminAuthUtil;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 管理员权限拦截器：拦截 /admin/* 全部请求。
 * 只认可服务端 session 中的管理员标记，普通用户无法通过 URL 绕过。
 * 注意：本过滤器仅使用注解注册，web.xml 中不再重复注册，避免重复执行。
 */
@WebFilter("/admin/*")
public class AdminFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // 无需初始化
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        String contextPath = req.getContextPath();
        String path = req.getServletPath();
        HttpSession session = req.getSession(false);

        boolean isLoginRequest = "/admin".equals(path) || "/admin/login".equals(path);
        boolean isPasswordRequest = "/admin/password".equals(path);
        boolean isLogoutRequest = "/admin/logout".equals(path);
        boolean adminLoggedIn = AdminAuthUtil.isAdmin(session);

        // 管理员登录页：已登录则直接进入看板
        if (isLoginRequest) {
            if (adminLoggedIn) {
                resp.sendRedirect(contextPath + "/admin/dashboard");
                return;
            }
            chain.doFilter(request, response);
            return;
        }

        // 未登录管理员一律回到登录页
        if (!adminLoggedIn) {
            resp.sendRedirect(contextPath + "/admin/login");
            return;
        }

        // 首次登录必须修改密码，修改前只允许访问改密页和退出
        if (AdminAuthUtil.mustChangePassword(session) && !isPasswordRequest && !isLogoutRequest) {
            resp.sendRedirect(contextPath + "/admin/password");
            return;
        }

        // 后台页面禁止浏览器缓存，防止退出后通过后退查看
        resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // 无需清理
    }
}
