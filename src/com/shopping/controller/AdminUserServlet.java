package com.shopping.controller;

import com.shopping.dao.OrderDAO;
import com.shopping.dao.UserDAO;
import com.shopping.model.User;
import com.shopping.util.AdminAuthUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 管理员用户管理（本轮为只读：搜索、分页、查看用户统计信息）。
 * 页面不展示用户密码。
 */
@WebServlet("/admin/users")
public class AdminUserServlet extends HttpServlet {

    private static final int PAGE_SIZE = 10;

    private UserDAO userDAO;
    private OrderDAO orderDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
        orderDAO = new OrderDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        if (!ensureAdmin(request, response)) {
            return;
        }

        String keyword = request.getParameter("keyword");
        keyword = keyword == null ? null : keyword.trim();

        int page = AdminAuthUtil.parsePage(request.getParameter("page"));
        int total = userDAO.countUsers(keyword);
        int totalPages = total == 0 ? 1 : (int) Math.ceil(total / (double) PAGE_SIZE);
        if (page > totalPages) {
            page = totalPages;
        }

        List<User> users = userDAO.searchUsers(keyword, (page - 1) * PAGE_SIZE, PAGE_SIZE);

        request.setAttribute("users", users);
        request.setAttribute("keyword", keyword);
        request.setAttribute("page", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("total", total);

        // 查看某个用户详情（仅展示基本信息与统计，不展示密码）
        int userId = AdminAuthUtil.parsePositiveInt(request.getParameter("id"));
        if (userId > 0) {
            User detailUser = userDAO.getUserById(userId);
            if (detailUser == null) {
                request.setAttribute("detailError", "用户不存在");
            } else {
                request.setAttribute("detailUser", detailUser);
                request.setAttribute("userOrderCount", orderDAO.countOrdersByUserId(userId));
                request.setAttribute("userTotalSpent", orderDAO.sumSpentByUserId(userId));
            }
        }

        request.getRequestDispatcher("/admin/users.jsp").forward(request, response);
    }

    private boolean ensureAdmin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (!AdminAuthUtil.isAdmin(session)) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return false;
        }
        return true;
    }
}
