package com.shopping.controller;

import com.shopping.dao.OrderDAO;
import com.shopping.dao.OrderItemDAO;
import com.shopping.dao.ProductDAO;
import com.shopping.dao.UserDAO;
import com.shopping.model.Order;
import com.shopping.model.OrderItem;
import com.shopping.model.Product;
import com.shopping.model.User;
import com.shopping.util.AdminAuthUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 管理员订单管理：列表筛选、订单详情、状态流转。
 * 状态值沿用数据库 orders.status 的既有枚举，不新增不兼容状态。
 */
@WebServlet("/admin/orders")
public class AdminOrderServlet extends HttpServlet {

    private static final int PAGE_SIZE = 10;

    private OrderDAO orderDAO;
    private OrderItemDAO orderItemDAO;
    private ProductDAO productDAO;
    private UserDAO userDAO;

    @Override
    public void init() {
        orderDAO = new OrderDAO();
        orderItemDAO = new OrderItemDAO();
        productDAO = new ProductDAO();
        userDAO = new UserDAO();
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

        String action = request.getParameter("action");
        if ("detail".equals(action) || request.getParameter("id") != null) {
            showDetail(request, response);
        } else {
            listOrders(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (!ensureAdmin(request, response)) {
            return;
        }

        if ("updateStatus".equals(request.getParameter("action"))) {
            updateStatus(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/orders");
        }
    }

    // ---------------- 列表 ----------------

    private void listOrders(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String orderNumber = clean(request.getParameter("orderNumber"));
        String username = clean(request.getParameter("username"));
        String status = clean(request.getParameter("status"));
        String startDate = cleanDate(request.getParameter("startDate"));
        String endDate = cleanDate(request.getParameter("endDate"));

        if (status != null && !status.isEmpty() && !AdminAuthUtil.isValidStatus(status)) {
            status = null;
        }

        int page = AdminAuthUtil.parsePage(request.getParameter("page"));
        int total = orderDAO.countOrdersForAdmin(orderNumber, username, status, startDate, endDate);
        int totalPages = total == 0 ? 1 : (int) Math.ceil(total / (double) PAGE_SIZE);
        if (page > totalPages) {
            page = totalPages;
        }

        List<Order> orders = orderDAO.searchOrdersForAdmin(orderNumber, username, status,
                startDate, endDate, (page - 1) * PAGE_SIZE, PAGE_SIZE);

        request.setAttribute("orders", orders);
        request.setAttribute("orderNumber", orderNumber);
        request.setAttribute("username", username);
        request.setAttribute("status", status);
        request.setAttribute("startDate", startDate);
        request.setAttribute("endDate", endDate);
        request.setAttribute("page", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("total", total);

        request.getRequestDispatcher("/admin/orders.jsp").forward(request, response);
    }

    // ---------------- 详情 ----------------

    private void showDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = AdminAuthUtil.parsePositiveInt(request.getParameter("id"));
        if (id <= 0) {
            request.getSession().setAttribute("adminFlashError", "无效的订单 ID");
            response.sendRedirect(request.getContextPath() + "/admin/orders");
            return;
        }

        Order order = orderDAO.getOrderById(id);
        if (order == null) {
            request.getSession().setAttribute("adminFlashError", "订单不存在");
            response.sendRedirect(request.getContextPath() + "/admin/orders");
            return;
        }

        List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(id);
        User orderUser = userDAO.getUserById(order.getUserId());
        if (orderUser != null) {
            order.setUsername(orderUser.getUsername());
        }

        // 构建允许流转的下一状态选项
        List<Map<String, String>> nextStatuses = new ArrayList<>();
        for (String next : AdminAuthUtil.getNextStatuses(order.getStatus())) {
            Map<String, String> option = new LinkedHashMap<>();
            option.put("value", next);
            option.put("text", AdminAuthUtil.getStatusText(next));
            nextStatuses.add(option);
        }

        request.setAttribute("order", order);
        request.setAttribute("orderItems", orderItems);
        request.setAttribute("orderUser", orderUser);
        request.setAttribute("nextStatuses", nextStatuses);

        request.getRequestDispatcher("/admin/order-detail.jsp").forward(request, response);
    }

    // ---------------- 状态更新 ----------------

    private void updateStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String ctx = request.getContextPath();
        int id = AdminAuthUtil.parsePositiveInt(request.getParameter("id"));
        String newStatus = clean(request.getParameter("status"));

        if (id <= 0) {
            request.getSession().setAttribute("adminFlashError", "无效的订单 ID");
            response.sendRedirect(ctx + "/admin/orders");
            return;
        }

        String redirectDetail = ctx + "/admin/orders?action=detail&id=" + id;

        Order order = orderDAO.getOrderById(id);
        if (order == null) {
            request.getSession().setAttribute("adminFlashError", "订单不存在");
            response.sendRedirect(ctx + "/admin/orders");
            return;
        }

        if (!AdminAuthUtil.isValidStatus(newStatus)) {
            request.getSession().setAttribute("adminFlashError", "无效的订单状态");
            response.sendRedirect(redirectDetail);
            return;
        }

        if (!AdminAuthUtil.isValidTransition(order.getStatus(), newStatus)) {
            request.getSession().setAttribute("adminFlashError",
                    "当前状态为“" + AdminAuthUtil.getStatusText(order.getStatus())
                            + "”，不允许变更为“" + AdminAuthUtil.getStatusText(newStatus) + "”");
            response.sendRedirect(redirectDetail);
            return;
        }

        if (!orderDAO.updateOrderStatus(id, newStatus)) {
            request.getSession().setAttribute("adminFlashError", "订单状态更新失败，请稍后重试");
            response.sendRedirect(redirectDetail);
            return;
        }

        // 取消订单时恢复商品库存，与前台取消订单逻辑保持一致（不修改订单金额）
        if ("cancelled".equals(newStatus)) {
            restoreStock(id);
        }

        request.getSession().setAttribute("adminFlashSuccess",
                "订单状态已更新为“" + AdminAuthUtil.getStatusText(newStatus) + "”");
        response.sendRedirect(redirectDetail);
    }

    private void restoreStock(int orderId) {
        List<OrderItem> items = orderItemDAO.getOrderItemsByOrderId(orderId);
        for (OrderItem item : items) {
            Product product = productDAO.getProductById(item.getProductId());
            if (product != null) {
                product.setStock(product.getStock() + item.getQuantity());
                productDAO.updateProduct(product);
            }
        }
    }

    // ---------------- 通用 ----------------

    private boolean ensureAdmin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (!AdminAuthUtil.isAdmin(session)) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return false;
        }
        return true;
    }

    private String clean(String value) {
        return value == null ? null : value.trim();
    }

    /** 仅接受 yyyy-MM-dd，非法日期忽略，避免影响 SQL 查询 */
    private String cleanDate(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        String date = value.trim();
        return date.matches("\\d{4}-\\d{2}-\\d{2}") ? date : null;
    }
}
