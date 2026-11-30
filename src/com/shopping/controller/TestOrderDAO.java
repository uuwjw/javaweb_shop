package com.shopping.controller;

import com.shopping.dao.OrderDAO;
import com.shopping.model.Order;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Timestamp;

@WebServlet("/testOrderDAO")
public class TestOrderDAO extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html>");
        out.println("<html>");
        out.println("<head>");
        out.println("<meta charset='UTF-8'>");
        out.println("<title>测试OrderDAO</title>");
        out.println("</head>");
        out.println("<body>");
        out.println("<h1>测试OrderDAO</h1>");
        
        try {
            OrderDAO orderDAO = new OrderDAO();
            
            // 创建一个测试订单
            Order order = new Order();
            order.setOrderNumber("TEST" + System.currentTimeMillis());
            order.setUserId(1);
            order.setShippingAddress("测试地址");
            order.setStatus("pending");
            order.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            order.setUpdatedAt(new Timestamp(System.currentTimeMillis()));
            
            out.println("<p>创建测试订单...</p>");
            
            // 尝试添加订单
            int orderId = orderDAO.addOrder(order);
            out.println("<p>添加订单结果: orderId = " + orderId + "</p>");
            
            if (orderId > 0) {
                out.println("<p style='color:green;'>✓ 订单创建成功</p>");
                
                // 尝试获取订单
                Order retrievedOrder = orderDAO.getOrderById(orderId);
                if (retrievedOrder != null) {
                    out.println("<p style='color:green;'>✓ 订单查询成功: " + retrievedOrder.getOrderNumber() + "</p>");
                } else {
                    out.println("<p style='color:red;'>✗ 订单查询失败</p>");
                }
                
                // 尝试删除订单
                boolean deleted = orderDAO.deleteOrder(orderId);
                if (deleted) {
                    out.println("<p style='color:green;'>✓ 订单删除成功</p>");
                } else {
                    out.println("<p style='color:red;'>✗ 订单删除失败</p>");
                }
            } else {
                out.println("<p style='color:red;'>✗ 订单创建失败</p>");
            }
            
        } catch (Exception e) {
            out.println("<p style='color:red;'>✗ 测试过程中出现异常: " + e.getMessage() + "</p>");
            e.printStackTrace(out);
        }
        
        out.println("</body>");
        out.println("</html>");
    }
}