package com.shopping.controller;

import com.shopping.dao.AdminDAO;
import com.shopping.model.User;
import com.shopping.util.AdminAuthUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 管理员登录、首次登录改密入口。
 * 映射：/admin、/admin/login、/admin/password
 */
@WebServlet({"/admin", "/admin/login", "/admin/password"})
public class AdminLoginServlet extends HttpServlet {

    private static final int MAX_FAIL_COUNT = 5;
    private static final long LOCK_MILLIS = 60 * 1000L;

    private AdminDAO adminDAO;

    @Override
    public void init() {
        adminDAO = new AdminDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (isPasswordPath(request)) {
            request.getRequestDispatcher("/admin/password.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (isPasswordPath(request)) {
            changePassword(request, response);
        } else {
            login(request, response);
        }
    }

    private void login(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = trim(request.getParameter("username"));
        String password = request.getParameter("password");

        if (username == null || username.isEmpty() || password == null || password.trim().isEmpty()) {
            forwardLogin(request, response, "请输入用户名和密码");
            return;
        }

        HttpSession session = request.getSession(true);

        // 简单登录失败限制：连续失败 5 次，锁定 60 秒
        Long lockUntil = (Long) session.getAttribute("adminLoginLockUntil");
        long now = System.currentTimeMillis();
        if (lockUntil != null && lockUntil > now) {
            forwardLogin(request, response, "登录尝试过于频繁，请稍后再试");
            return;
        }
        if (lockUntil != null && lockUntil <= now) {
            session.removeAttribute("adminLoginLockUntil");
            session.removeAttribute("adminLoginFailCount");
        }

        User admin = adminDAO.authenticateAdmin(username, password.trim());
        if (admin == null) {
            Integer failCount = (Integer) session.getAttribute("adminLoginFailCount");
            int next = failCount == null ? 1 : failCount + 1;
            if (next >= MAX_FAIL_COUNT) {
                session.setAttribute("adminLoginLockUntil", now + LOCK_MILLIS);
                session.setAttribute("adminLoginFailCount", 0);
            } else {
                session.setAttribute("adminLoginFailCount", next);
            }
            // 统一错误提示，不泄露账号是否存在
            forwardLogin(request, response, "用户名或密码不正确");
            return;
        }

        // 防止会话固定攻击：登录成功后更换新 session
        session.invalidate();
        HttpSession newSession = request.getSession(true);
        newSession.setMaxInactiveInterval(30 * 60);
        newSession.setAttribute(AdminAuthUtil.SESSION_ADMIN, admin);
        newSession.setAttribute(AdminAuthUtil.SESSION_IS_ADMIN, Boolean.TRUE);
        newSession.setAttribute(AdminAuthUtil.SESSION_MUST_CHANGE, admin.isMustChangePassword());
        newSession.setAttribute("adminId", admin.getId());
        newSession.setAttribute("adminName", admin.getUsername());

        if (admin.isMustChangePassword()) {
            response.sendRedirect(request.getContextPath() + "/admin/password");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        }
    }

    private void changePassword(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User admin = AdminAuthUtil.getAdmin(session);
        if (admin == null) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }

        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (currentPassword == null || currentPassword.trim().isEmpty()) {
            forwardPassword(request, response, "请输入当前密码");
            return;
        }
        if (newPassword == null || newPassword.trim().isEmpty()) {
            forwardPassword(request, response, "请输入新密码");
            return;
        }
        if (newPassword.trim().length() < 8) {
            forwardPassword(request, response, "新密码至少 8 位");
            return;
        }
        if (!newPassword.trim().equals(confirmPassword == null ? null : confirmPassword.trim())) {
            forwardPassword(request, response, "两次输入的新密码不一致");
            return;
        }
        if (newPassword.trim().equals(currentPassword.trim())) {
            forwardPassword(request, response, "新密码不能与当前密码相同");
            return;
        }

        // 服务端再次校验管理员身份与当前密码
        if (adminDAO.authenticateAdmin(admin.getUsername(), currentPassword.trim()) == null) {
            forwardPassword(request, response, "当前密码不正确");
            return;
        }

        if (adminDAO.changeAdminPassword(admin.getId(), newPassword.trim())) {
            admin.setPassword(newPassword.trim());
            admin.setMustChangePassword(false);
            session.setAttribute(AdminAuthUtil.SESSION_ADMIN, admin);
            session.setAttribute(AdminAuthUtil.SESSION_MUST_CHANGE, Boolean.FALSE);
            session.setAttribute("adminFlashSuccess", "密码修改成功，请妥善保管新密码");
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        } else {
            forwardPassword(request, response, "密码修改失败，请稍后重试");
        }
    }

    private void forwardLogin(HttpServletRequest request, HttpServletResponse response, String error)
            throws ServletException, IOException {
        request.setAttribute("errorMessage", error);
        request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
    }

    private void forwardPassword(HttpServletRequest request, HttpServletResponse response, String error)
            throws ServletException, IOException {
        request.setAttribute("errorMessage", error);
        request.getRequestDispatcher("/admin/password.jsp").forward(request, response);
    }

    private boolean isPasswordPath(HttpServletRequest request) {
        return "/admin/password".equals(request.getServletPath());
    }

    private String trim(String value) {
        return value == null ? null : value.trim();
    }
}
