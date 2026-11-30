package com.shopping.controller;

import com.shopping.dao.UserDAO;
import com.shopping.dao.OrderDAO;
import com.shopping.model.User;
import com.shopping.model.Order;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/user")
public class UserServlet extends HttpServlet {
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

        String action = request.getParameter("action");

        if ("logout".equals(action)) {
            logoutUser(request, response);
        } else if ("checkUsername".equals(action)) {
            checkUsernameExists(request, response);
        } else if ("profile".equals(action)) {
            showUserProfile(request, response);
        } else if ("addresses".equals(action)) {
            showUserAddresses(request, response);
        } else if ("security".equals(action)) {
            showUserSecurity(request, response);
        } else {
            // 默认显示个人中心页面
            showUserProfile(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("register".equals(action)) {
            registerUser(request, response);
        } else if ("login".equals(action)) {
            loginUser(request, response);
        } else if ("update".equals(action)) {
            updateUser(request, response);
        } else if ("updatePassword".equals(action)) {
            updatePassword(request, response);
        } else if ("addAddress".equals(action)) {
            addUserAddress(request, response);
        } else if ("updateAddress".equals(action)) {
            updateUserAddress(request, response);
        } else if ("deleteAddress".equals(action)) {
            deleteUserAddress(request, response);
        }
    }

    private void registerUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 获取表单数据
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");

        // 验证输入
        StringBuilder errorMessage = new StringBuilder();

        if (username == null || username.trim().isEmpty()) {
            errorMessage.append("用户名不能为空<br>");
        } else if (username.length() < 3) {
            errorMessage.append("用户名至少3个字符<br>");
        } else if (userDAO.isUsernameExists(username)) {
            errorMessage.append("用户名已存在<br>");
        }

        if (password == null || password.trim().isEmpty()) {
            errorMessage.append("密码不能为空<br>");
        } else if (password.length() < 6) {
            errorMessage.append("密码至少6位<br>");
        }

        if (!password.equals(confirmPassword)) {
            errorMessage.append("两次输入的密码不一致<br>");
        }

        if (email == null || email.trim().isEmpty()) {
            errorMessage.append("邮箱不能为空<br>");
        } else if (!email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            errorMessage.append("邮箱格式不正确<br>");
        } else if (userDAO.isEmailExists(email)) {
            errorMessage.append("邮箱已被注册<br>");
        }

        if (phone != null && !phone.trim().isEmpty() && !phone.matches("^1[3-9]\\d{9}$")) {
            errorMessage.append("手机号格式不正确<br>");
        }

        // 如果有错误，返回注册页面
        if (errorMessage.length() > 0) {
            request.setAttribute("errorMessage", errorMessage.toString());
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        // 创建用户对象
        User user = new User(username.trim(), password.trim(), email.trim());
        user.setPhone(phone != null ? phone.trim() : null);
        user.setAddress(address != null ? address.trim() : null);

        // 注册用户
        if (userDAO.register(user)) {
            request.setAttribute("successMessage", "注册成功！请登录");
            response.sendRedirect("login.jsp");
        } else {
            request.setAttribute("errorMessage", "注册失败，请稍后重试");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }

    private void loginUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String redirectUrl = request.getParameter("redirect");

        // 验证输入
        if (username == null || username.trim().isEmpty() ||
                password == null || password.trim().isEmpty()) {

            request.setAttribute("errorMessage", "用户名和密码不能为空");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        User user = userDAO.login(username.trim(), password.trim());

        if (user != null) {
            // 登录成功，设置session
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("userEmail", user.getEmail());

            // 设置session超时时间（30分钟）
            session.setMaxInactiveInterval(30 * 60);

            // 如果有重定向URL，跳转到该URL
            if (redirectUrl != null && !redirectUrl.trim().isEmpty()) {
                response.sendRedirect(redirectUrl);
            } else {
                response.sendRedirect("index.jsp");
            }
        } else {
            request.setAttribute("errorMessage", "用户名或密码错误");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    private void logoutUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session != null) {
            // 清除session中的所有属性
            session.invalidate();
        }

        // 重定向到登录页面
        response.sendRedirect("login.jsp");
    }

    private void checkUsernameExists(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        boolean exists = false;

        if (username != null && !username.trim().isEmpty()) {
            exists = userDAO.isUsernameExists(username.trim());
        }

        // 返回JSON响应
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = response.getWriter();
        out.print("{\"exists\": " + exists + "}");
        out.flush();
    }

    private void showUserProfile(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        User user = userDAO.getUserById(userId);
        
        // 不再获取用户的订单列表
        // List<Order> userOrders = orderDAO.getOrdersByUserId(userId);

        if (user != null) {
            request.setAttribute("userProfile", user);
            // 不再传递用户订单信息
            // request.setAttribute("userOrders", userOrders);
            request.getRequestDispatcher("/user-profile.jsp").forward(request, response);
        } else {
            request.setAttribute("errorMessage", "用户信息不存在");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    private void showUserAddresses(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        User user = userDAO.getUserById(userId);

        if (user != null) {
            request.setAttribute("userProfile", user);
            request.getRequestDispatcher("/user-addresses.jsp").forward(request, response);
        } else {
            request.setAttribute("errorMessage", "用户信息不存在");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    private void addUserAddress(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        String address = request.getParameter("address");
        String phone = request.getParameter("phone");
        String receiver = request.getParameter("receiver");

        // 验证输入
        if (address == null || address.trim().isEmpty()) {
            request.setAttribute("errorMessage", "收货地址不能为空");
            showUserAddresses(request, response);
            return;
        }

        if (phone == null || phone.trim().isEmpty()) {
            request.setAttribute("errorMessage", "联系电话不能为空");
            showUserAddresses(request, response);
            return;
        }

        if (receiver == null || receiver.trim().isEmpty()) {
            request.setAttribute("errorMessage", "收货人姓名不能为空");
            showUserAddresses(request, response);
            return;
        }

        // 这里应该调用地址DAO来添加地址，暂时直接更新用户默认地址
        User user = userDAO.getUserById(userId);
        if (user != null) {
            user.setAddress(address.trim() + " (收货人: " + receiver.trim() + ", 电话: " + phone.trim() + ")");
            
            if (userDAO.updateUser(user)) {
                // 更新session中的用户信息
                session.setAttribute("user", user);
                request.setAttribute("successMessage", "收货地址添加成功");
            } else {
                request.setAttribute("errorMessage", "地址添加失败，请稍后重试");
            }
        } else {
            request.setAttribute("errorMessage", "用户不存在");
        }

        showUserAddresses(request, response);
    }

    private void updateUserAddress(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        String address = request.getParameter("address");

        // 验证输入
        if (address == null || address.trim().isEmpty()) {
            request.setAttribute("errorMessage", "收货地址不能为空");
            showUserAddresses(request, response);
            return;
        }

        // 更新用户地址
        User user = userDAO.getUserById(userId);
        if (user != null) {
            user.setAddress(address.trim());
            
            if (userDAO.updateUser(user)) {
                // 更新session中的用户信息
                session.setAttribute("user", user);
                request.setAttribute("successMessage", "收货地址更新成功");
            } else {
                request.setAttribute("errorMessage", "地址更新失败，请稍后重试");
            }
        } else {
            request.setAttribute("errorMessage", "用户不存在");
        }

        showUserAddresses(request, response);
    }

    private void deleteUserAddress(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // 删除用户地址（这里只是清空地址字段）
        User user = userDAO.getUserById(userId);
        if (user != null) {
            user.setAddress("");
            
            if (userDAO.updateUser(user)) {
                // 更新session中的用户信息
                session.setAttribute("user", user);
                request.setAttribute("successMessage", "收货地址删除成功");
            } else {
                request.setAttribute("errorMessage", "地址删除失败，请稍后重试");
            }
        } else {
            request.setAttribute("errorMessage", "用户不存在");
        }

        showUserAddresses(request, response);
    }

    private void updateUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // 获取表单数据
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");

        // 验证输入
        if (email == null || email.trim().isEmpty()) {
            request.setAttribute("errorMessage", "邮箱不能为空");
            request.getRequestDispatcher("/user-profile.jsp").forward(request, response);
            return;
        }

        // 更新用户信息
        User user = userDAO.getUserById(userId);
        if (user != null) {
            user.setEmail(email.trim());
            user.setPhone(phone != null ? phone.trim() : null);
            user.setAddress(address != null ? address.trim() : null);

            if (userDAO.updateUser(user)) {
                // 更新session中的用户信息
                session.setAttribute("user", user);
                session.setAttribute("userEmail", user.getEmail());

                request.setAttribute("successMessage", "个人信息更新成功");
            } else {
                request.setAttribute("errorMessage", "更新失败，请稍后重试");
            }
        } else {
            request.setAttribute("errorMessage", "用户不存在");
        }

        // 不再获取用户订单信息
        // List<Order> userOrders = orderDAO.getOrdersByUserId(userId);
        // request.setAttribute("userOrders", userOrders);
        
        request.getRequestDispatcher("/user-profile.jsp").forward(request, response);
    }

    private void updatePassword(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // 获取表单数据
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        // 验证当前密码
        String username = (String) session.getAttribute("username");
        User user = userDAO.login(username, currentPassword);

        if (user == null) {
            request.setAttribute("errorMessage", "当前密码不正确");
            request.getRequestDispatcher("/user-profile.jsp").forward(request, response);
            return;
        }

        // 验证新密码
        if (newPassword == null || newPassword.trim().isEmpty()) {
            request.setAttribute("errorMessage", "新密码不能为空");
            request.getRequestDispatcher("/user-profile.jsp").forward(request, response);
            return;
        }

        if (newPassword.length() < 6) {
            request.setAttribute("errorMessage", "新密码至少6位");
            request.getRequestDispatcher("/user-profile.jsp").forward(request, response);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("errorMessage", "两次输入的密码不一致");
            request.getRequestDispatcher("/user-profile.jsp").forward(request, response);
            return;
        }

        // 更新密码
        if (userDAO.updatePassword(userId, newPassword.trim())) {
            request.setAttribute("successMessage", "密码修改成功");
        } else {
            request.setAttribute("errorMessage", "密码修改失败，请稍后重试");
        }

        // 不再获取用户订单信息
        // List<Order> userOrders = orderDAO.getOrdersByUserId(userId);
        // request.setAttribute("userOrders", userOrders);
        
        request.getRequestDispatcher("/user-profile.jsp").forward(request, response);
    }

    private void showUserSecurity(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        User user = userDAO.getUserById(userId);

        if (user != null) {
            request.setAttribute("userProfile", user);
            request.getRequestDispatcher("/user-security.jsp").forward(request, response);
        } else {
            request.setAttribute("errorMessage", "用户信息不存在");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }
}