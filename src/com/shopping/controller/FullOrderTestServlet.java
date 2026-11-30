package com.shopping.controller;

import com.shopping.dao.*;
import com.shopping.model.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.List;
import java.util.UUID;

@WebServlet("/fullOrderTest")
public class FullOrderTestServlet extends HttpServlet {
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
        out.println("<title>完整订单流程测试</title>");
        out.println("</head>");
        out.println("<body>");
        out.println("<h1>完整订单流程测试</h1>");
        
        try {
            // 测试各个组件
            testDatabaseConnection(out);
            testCartDAO(out);
            testProductDAO(out);
            testOrderDAO(out);
            testOrderItemDAO(out);
            
            out.println("<h2>测试完成</h2>");
            out.println("<p>如果以上测试都通过了，订单功能应该可以正常工作。</p>");
            out.println("<p><a href='order?action=confirm'>点击这里测试真实的订单创建流程</a></p>");
            
        } catch (Exception e) {
            out.println("<p style='color:red;'>✗ 测试过程中出现异常: " + e.getMessage() + "</p>");
            e.printStackTrace(out);
        }
        
        out.println("</body>");
        out.println("</html>");
    }
    
    private void testDatabaseConnection(PrintWriter out) {
        out.println("<h2>1. 测试数据库连接</h2>");
        try {
            DBConnection.getConnection().close();
            out.println("<p style='color:green;'>✓ 数据库连接成功</p>");
        } catch (Exception e) {
            out.println("<p style='color:red;'>✗ 数据库连接失败: " + e.getMessage() + "</p>");
        }
    }
    
    private void testCartDAO(PrintWriter out) {
        out.println("<h2>2. 测试CartDAO</h2>");
        try {
            CartDAO cartDAO = new CartDAO();
            List<CartItem> items = cartDAO.getCartItems(1);
            out.println("<p style='color:green;'>✓ CartDAO工作正常，用户1的购物车中有 " + items.size() + " 个商品</p>");
        } catch (Exception e) {
            out.println("<p style='color:red;'>✗ CartDAO测试失败: " + e.getMessage() + "</p>");
        }
    }
    
    private void testProductDAO(PrintWriter out) {
        out.println("<h2>3. 测试ProductDAO</h2>");
        try {
            ProductDAO productDAO = new ProductDAO();
            List<Product> products = productDAO.getAllProducts();
            out.println("<p style='color:green;'>✓ ProductDAO工作正常，共有 " + products.size() + " 个商品</p>");
            
            if (!products.isEmpty()) {
                Product product = productDAO.getProductById(products.get(0).getId());
                if (product != null) {
                    out.println("<p style='color:green;'>✓ 获取单个商品成功: " + product.getName() + "</p>");
                } else {
                    out.println("<p style='color:red;'>✗ 获取单个商品失败</p>");
                }
            }
        } catch (Exception e) {
            out.println("<p style='color:red;'>✗ ProductDAO测试失败: " + e.getMessage() + "</p>");
        }
    }
    
    private void testOrderDAO(PrintWriter out) {
        out.println("<h2>4. 测试OrderDAO</h2>");
        try {
            OrderDAO orderDAO = new OrderDAO();
            
            // 创建测试订单
            Order order = new Order();
            order.setOrderNumber("TEST" + System.currentTimeMillis());
            order.setUserId(1);
            order.setShippingAddress("测试地址");
            order.setStatus("pending");
            order.setTotalAmount(new BigDecimal("99.99"));
            order.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            order.setUpdatedAt(new Timestamp(System.currentTimeMillis()));
            
            int orderId = orderDAO.addOrder(order);
            out.println("<p>创建订单，返回ID: " + orderId + "</p>");
            
            if (orderId > 0) {
                out.println("<p style='color:green;'>✓ 订单创建成功</p>");
                
                // 查询订单
                Order retrievedOrder = orderDAO.getOrderById(orderId);
                if (retrievedOrder != null) {
                    out.println("<p style='color:green;'>✓ 订单查询成功: " + retrievedOrder.getOrderNumber() + "</p>");
                } else {
                    out.println("<p style='color:red;'>✗ 订单查询失败</p>");
                }
                
                // 更新订单
                retrievedOrder.setStatus("processing");
                boolean updated = orderDAO.updateOrder(retrievedOrder);
                if (updated) {
                    out.println("<p style='color:green;'>✓ 订单更新成功</p>");
                } else {
                    out.println("<p style='color:red;'>✗ 订单更新失败</p>");
                }
                
                // 删除订单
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
            out.println("<p style='color:red;'>✗ OrderDAO测试失败: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
    }
    
    private void testOrderItemDAO(PrintWriter out) {
        out.println("<h2>5. 测试OrderItemDAO</h2>");
        try {
            OrderItemDAO orderItemDAO = new OrderItemDAO();
            OrderDAO orderDAO = new OrderDAO();
            
            // 先创建一个订单
            Order order = new Order();
            order.setOrderNumber("TEST" + System.currentTimeMillis());
            order.setUserId(1);
            order.setShippingAddress("测试地址");
            order.setStatus("pending");
            order.setTotalAmount(new BigDecimal("99.99"));
            order.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            order.setUpdatedAt(new Timestamp(System.currentTimeMillis()));
            
            int orderId = orderDAO.addOrder(order);
            
            if (orderId > 0) {
                // 创建订单项
                OrderItem orderItem = new OrderItem();
                orderItem.setOrderId(orderId);
                orderItem.setProductId(1);
                orderItem.setProductName("测试商品");
                orderItem.setQuantity(2);
                orderItem.setPrice(new BigDecimal("49.99"));
                
                boolean added = orderItemDAO.addOrderItem(orderItem);
                if (added) {
                    out.println("<p style='color:green;'>✓ 订单项创建成功</p>");
                    
                    // 查询订单项
                    List<OrderItem> items = orderItemDAO.getOrderItemsByOrderId(orderId);
                    out.println("<p>查询到 " + items.size() + " 个订单项</p>");
                    if (!items.isEmpty()) {
                        out.println("<p style='color:green;'>✓ 订单项查询成功</p>");
                    } else {
                        out.println("<p style='color:red;'>✗ 订单项查询失败</p>");
                    }
                    
                    // 删除订单项
                    boolean deleted = orderItemDAO.deleteOrderItemsByOrderId(orderId);
                    if (deleted) {
                        out.println("<p style='color:green;'>✓ 订单项删除成功</p>");
                    } else {
                        out.println("<p style='color:red;'>✗ 订单项删除失败</p>");
                    }
                } else {
                    out.println("<p style='color:red;'>✗ 订单项创建失败</p>");
                }
                
                // 清理订单
                orderDAO.deleteOrder(orderId);
            }
        } catch (Exception e) {
            out.println("<p style='color:red;'>✗ OrderItemDAO测试失败: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
    }
}