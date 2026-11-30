package com.shopping.dao;

import com.shopping.model.Order;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderDAO {

    public int addOrder(Order order) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            String sql = "INSERT INTO orders (order_number, user_id, total_amount, status, shipping_address, payment_method, created_at, updated_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            pstmt.setString(1, order.getOrderNumber());
            pstmt.setInt(2, order.getUserId());

            // 处理total_amount可能为null的情况
            if (order.getTotalAmount() != null) {
                pstmt.setBigDecimal(3, order.getTotalAmount());
            } else {
                pstmt.setBigDecimal(3, java.math.BigDecimal.ZERO);
            }

            pstmt.setString(4, order.getStatus());
            pstmt.setString(5, order.getShippingAddress());
            pstmt.setString(6, order.getPaymentMethod()); // 添加支付方式

            // 处理created_at和updated_at可能为null的情况
            if (order.getCreatedAt() != null) {
                pstmt.setTimestamp(7, order.getCreatedAt());
            } else {
                pstmt.setTimestamp(7, new Timestamp(System.currentTimeMillis()));
            }

            if (order.getUpdatedAt() != null) {
                pstmt.setTimestamp(8, order.getUpdatedAt());
            } else {
                pstmt.setTimestamp(8, new Timestamp(System.currentTimeMillis()));
            }

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
            return -1;
        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        } finally {
            // 关闭资源
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    public List<Order> getOrdersByUserId(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Order> orders = new ArrayList<>();

        try {
            conn = DBConnection.getConnection();
            String sql = "SELECT * FROM orders WHERE user_id = ? ORDER BY created_at DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setOrderNumber(rs.getString("order_number"));
                order.setUserId(rs.getInt("user_id"));
                order.setTotalAmount(rs.getBigDecimal("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setShippingAddress(rs.getString("shipping_address"));
                order.setPaymentMethod(rs.getString("payment_method")); // 添加支付方式
                order.setCreatedAt(rs.getTimestamp("created_at"));
                order.setUpdatedAt(rs.getTimestamp("updated_at"));
                orders.add(order);
            }
            System.out.println("OrderDAO: 为用户ID " + userId + " 找到 " + orders.size() + " 个订单");
            return orders;
        } catch (SQLException e) {
            System.err.println("OrderDAO错误 - 获取用户订单失败: " + e.getMessage());
            e.printStackTrace();
            return orders;
        } finally {
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    public boolean updateOrder(Order order) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnection.getConnection();
            String sql = "UPDATE orders SET total_amount = ?, status = ?, shipping_address = ?, payment_method = ?, updated_at = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);

            // 处理total_amount可能为null的情况
            if (order.getTotalAmount() != null) {
                pstmt.setBigDecimal(1, order.getTotalAmount());
            } else {
                pstmt.setBigDecimal(1, java.math.BigDecimal.ZERO);
            }

            pstmt.setString(2, order.getStatus());
            pstmt.setString(3, order.getShippingAddress());
            pstmt.setString(4, order.getPaymentMethod()); // 添加支付方式

            // 处理updated_at可能为null的情况
            if (order.getUpdatedAt() != null) {
                pstmt.setTimestamp(5, order.getUpdatedAt());
            } else {
                pstmt.setTimestamp(5, new Timestamp(System.currentTimeMillis()));
            }

            pstmt.setInt(6, order.getId());

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            // 关闭资源
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    // 根据ID获取订单
    public Order getOrderById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            String sql = "SELECT * FROM orders WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setOrderNumber(rs.getString("order_number"));
                order.setUserId(rs.getInt("user_id"));
                order.setTotalAmount(rs.getBigDecimal("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setShippingAddress(rs.getString("shipping_address"));
                order.setPaymentMethod(rs.getString("payment_method")); // 添加支付方式
                order.setCreatedAt(rs.getTimestamp("created_at"));
                order.setUpdatedAt(rs.getTimestamp("updated_at"));
                return order;
            }
            return null;
        } catch (SQLException e) {
            System.err.println("OrderDAO错误 - 获取订单失败: " + e.getMessage());
            e.printStackTrace();
            return null;
        } finally {
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    // ==================== 管理员模块扩展：订单查询与状态更新 ====================

    /**
     * 后台订单列表查询（订单号 / 用户名 / 状态 / 日期范围 + 分页）
     * 日期参数格式：yyyy-MM-dd，由 Servlet 校验后再传入
     */
    public List<Order> searchOrdersForAdmin(String orderNumber, String username, String status,
                                            String startDate, String endDate, int offset, int limit) {
        List<Order> orders = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT o.*, u.username FROM orders o LEFT JOIN users u ON o.user_id = u.id WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendAdminOrderFilters(sql, params, orderNumber, username, status, startDate, endDate);
        sql.append(" ORDER BY o.created_at DESC, o.id DESC LIMIT ? OFFSET ?");
        params.add(limit);
        params.add(offset);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            bindAdminOrderParams(pstmt, params);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orders.add(extractOrderForAdmin(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("后台查询订单列表失败：" + e.getMessage());
        }
        return orders;
    }

    /** 后台订单总数（与列表筛选条件一致） */
    public int countOrdersForAdmin(String orderNumber, String username, String status,
                                   String startDate, String endDate) {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM orders o LEFT JOIN users u ON o.user_id = u.id WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendAdminOrderFilters(sql, params, orderNumber, username, status, startDate, endDate);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            bindAdminOrderParams(pstmt, params);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("后台统计订单数量失败：" + e.getMessage());
        }
        return 0;
    }

    /** 只更新订单状态与更新时间，不重新计算历史订单金额 */
    public boolean updateOrderStatus(int orderId, String status) {
        String sql = "UPDATE orders SET status = ?, updated_at = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, status);
            pstmt.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
            pstmt.setInt(3, orderId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("后台更新订单状态失败：" + e.getMessage());
            return false;
        }
    }

    /** 某用户的订单数量 */
    public int countOrdersByUserId(int userId) {
        String sql = "SELECT COUNT(*) FROM orders WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("统计用户订单数量失败：" + e.getMessage());
        }
        return 0;
    }

    /** 某用户的累计消费金额（已取消订单不计入） */
    public java.math.BigDecimal sumSpentByUserId(int userId) {
        String sql = "SELECT COALESCE(SUM(total_amount), 0) FROM orders WHERE user_id = ? AND status <> 'cancelled'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    java.math.BigDecimal value = rs.getBigDecimal(1);
                    return value == null ? java.math.BigDecimal.ZERO : value;
                }
            }
        } catch (SQLException e) {
            System.err.println("统计用户消费金额失败：" + e.getMessage());
        }
        return java.math.BigDecimal.ZERO;
    }

    private void appendAdminOrderFilters(StringBuilder sql, List<Object> params,
                                         String orderNumber, String username, String status,
                                         String startDate, String endDate) {
        if (orderNumber != null && !orderNumber.trim().isEmpty()) {
            sql.append(" AND o.order_number LIKE ?");
            params.add("%" + orderNumber.trim() + "%");
        }
        if (username != null && !username.trim().isEmpty()) {
            sql.append(" AND u.username LIKE ?");
            params.add("%" + username.trim() + "%");
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append(" AND o.status = ?");
            params.add(status.trim());
        }
        if (startDate != null && !startDate.trim().isEmpty()) {
            sql.append(" AND DATE(o.created_at) >= ?");
            params.add(startDate.trim());
        }
        if (endDate != null && !endDate.trim().isEmpty()) {
            sql.append(" AND DATE(o.created_at) <= ?");
            params.add(endDate.trim());
        }
    }

    private void bindAdminOrderParams(PreparedStatement pstmt, List<Object> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            Object value = params.get(i);
            if (value instanceof Integer) {
                pstmt.setInt(i + 1, (Integer) value);
            } else {
                pstmt.setString(i + 1, String.valueOf(value));
            }
        }
    }

    private Order extractOrderForAdmin(ResultSet rs) throws SQLException {
        Order order = new Order();
        order.setId(rs.getInt("id"));
        order.setOrderNumber(rs.getString("order_number"));
        order.setUserId(rs.getInt("user_id"));
        order.setTotalAmount(rs.getBigDecimal("total_amount"));
        order.setStatus(rs.getString("status"));
        order.setShippingAddress(rs.getString("shipping_address"));
        order.setPaymentMethod(rs.getString("payment_method"));
        order.setCreatedAt(rs.getTimestamp("created_at"));
        order.setUpdatedAt(rs.getTimestamp("updated_at"));
        order.setUsername(rs.getString("username"));
        return order;
    }

    // 删除订单
    public boolean deleteOrder(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnection.getConnection();
            String sql = "DELETE FROM orders WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);

            int rows = pstmt.executeUpdate();
            System.out.println("OrderDAO: 删除订单成功，影响行数: " + rows);
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("OrderDAO错误 - 删除订单失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}