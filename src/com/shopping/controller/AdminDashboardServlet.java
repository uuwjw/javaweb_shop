package com.shopping.controller;

import com.shopping.dao.AdminDAO;
import com.shopping.dao.ProductDAO;
import com.shopping.model.Product;
import com.shopping.util.AdminAuthUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * 管理员数据看板：所有数字均来自真实数据库查询。
 */
@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private static final int LOW_STOCK_THRESHOLD = 10;

    private AdminDAO adminDAO;
    private ProductDAO productDAO;

    @Override
    public void init() {
        adminDAO = new AdminDAO();
        productDAO = new ProductDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 服务端再次校验管理员身份（过滤器之外的双重保护）
        HttpSession session = request.getSession(false);
        if (!AdminAuthUtil.isAdmin(session)) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }

        int productCount = productDAO.countProducts();
        int userCount = adminDAO.countUsers();
        int orderCount = adminDAO.countOrders();
        int pendingCount = adminDAO.countPendingOrders();
        int lowStockCount = productDAO.countLowStock(LOW_STOCK_THRESHOLD);

        List<Product> lowStockProducts = productDAO.getLowStockProducts(LOW_STOCK_THRESHOLD, 8);
        List<Map<String, Object>> recentOrders = adminDAO.getRecentOrders(8);
        List<Map<String, Object>> salesTrend = adminDAO.getSalesTrend(7);
        boolean trendHasData = false;
        for (Map<String, Object> row : salesTrend) {
            Object count = row.get("count");
            if (count instanceof Integer && (Integer) count > 0) {
                trendHasData = true;
                break;
            }
        }

        request.setAttribute("productCount", productCount);
        request.setAttribute("userCount", userCount);
        request.setAttribute("orderCount", orderCount);
        request.setAttribute("pendingCount", pendingCount);
        request.setAttribute("lowStockCount", lowStockCount);
        request.setAttribute("lowStockThreshold", LOW_STOCK_THRESHOLD);
        request.setAttribute("totalSales", adminDAO.sumTotalSales());
        request.setAttribute("todaySales", adminDAO.sumTodaySales());
        request.setAttribute("lowStockProducts", lowStockProducts);
        request.setAttribute("recentOrders", recentOrders);
        request.setAttribute("salesTrend", salesTrend);
        request.setAttribute("trendHasData", trendHasData);

        request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
    }
}
