package com.shopping.controller;

import com.shopping.dao.UserDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {
    private UserDAO userDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");

        if (email == null || email.trim().isEmpty()) {
            request.setAttribute("errorMessage", "请输入邮箱地址");
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
            return;
        }

        // 检查邮箱是否存在
        if (!userDAO.isEmailExists(email.trim())) {
            request.setAttribute("errorMessage", "该邮箱未注册");
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
            return;
        }

        // 在实际应用中，这里应该：
        // 1. 生成重置密码的token
        // 2. 将token保存到数据库
        // 3. 发送包含重置链接的邮件

        // 这里只是模拟
        request.setAttribute("successMessage", "重置密码的链接已发送到您的邮箱，请查收");
        request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
    }
}