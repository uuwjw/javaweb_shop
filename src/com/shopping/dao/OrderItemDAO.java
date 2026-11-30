package com.shopping.dao;

import com.shopping.model.OrderItem;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderItemDAO {

    public boolean addOrderItem(OrderItem orderItem) {
        // 修复SQL语句，明确指定要插入的字段，不包括生成列
        String sql = "INSERT INTO order_items (order_id, product_id, product_name, quantity, price) " +
                "VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, orderItem.getOrderId());
            pstmt.setInt(2, orderItem.getProductId());
            pstmt.setString(3, orderItem.getProductName());
            pstmt.setInt(4, orderItem.getQuantity());
            pstmt.setBigDecimal(5, orderItem.getPrice());

            int rows = pstmt.executeUpdate();
            System.out.println("OrderItemDAO: 添加订单项成功，影响行数: " + rows);
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("OrderItemDAO错误 - 添加订单项失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public List<OrderItem> getOrderItemsByOrderId(int orderId) {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT * FROM order_items WHERE order_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, orderId);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                OrderItem orderItem = new OrderItem();
                orderItem.setId(rs.getInt("id"));
                orderItem.setOrderId(rs.getInt("order_id"));
                orderItem.setProductId(rs.getInt("product_id"));
                orderItem.setProductName(rs.getString("product_name"));
                orderItem.setQuantity(rs.getInt("quantity"));
                orderItem.setPrice(rs.getBigDecimal("price"));
                // 注意：total_price由数据库生成列自动计算，不需要手动设置
                // 但我们仍然可以从数据库获取它的值
                orderItem.setTotalPrice(rs.getBigDecimal("total_price"));
                orderItems.add(orderItem);
            }
            System.out.println("OrderItemDAO: 为订单ID " + orderId + " 找到 " + orderItems.size() + " 个订单项");
            return orderItems;

        } catch (SQLException e) {
            System.err.println("OrderItemDAO错误 - 获取订单项失败: " + e.getMessage());
            e.printStackTrace();
            return orderItems;
        }
    }

    // 根据订单ID删除所有订单项
    public boolean deleteOrderItemsByOrderId(int orderId) {
        String sql = "DELETE FROM order_items WHERE order_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, orderId);
            int rows = pstmt.executeUpdate();
            System.out.println("OrderItemDAO: 删除订单项成功，影响行数: " + rows);
            return true;

        } catch (SQLException e) {
            System.err.println("OrderItemDAO错误 - 删除订单项失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // ... existing code ...
}