package com.shopping.dao;

import com.shopping.model.User;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 管理员模块数据访问层。
 * 仅包含管理员登录校验与数据看板统计，不覆盖已有业务查询。
 * 所有 SQL 均使用 PreparedStatement，资源使用 try-with-resources 关闭。
 */
public class AdminDAO {

    /** 校验管理员账号（用户名、密码、角色同时匹配） */
    public User authenticateAdmin(String username, String password) {
        String sql = "SELECT * FROM users WHERE username = ? AND password = ? AND role = 'ADMIN'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, username);
            pstmt.setString(2, password);

            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setUsername(rs.getString("username"));
                    user.setPassword(rs.getString("password"));
                    user.setEmail(rs.getString("email"));
                    user.setPhone(rs.getString("phone"));
                    user.setAddress(rs.getString("address"));
                    user.setCreatedAt(rs.getTimestamp("created_at"));
                    user.setRole(rs.getString("role"));
                    user.setMustChangePassword(rs.getInt("must_change_password") == 1);
                    return user;
                }
            }
        } catch (SQLException e) {
            System.err.println("AdminDAO: 管理员登录校验失败 - " + e.getMessage());
        }
        return null;
    }

    /** 修改管理员密码，并清除首次登录改密标记 */
    public boolean changeAdminPassword(int adminId, String newPassword) {
        String sql = "UPDATE users SET password = ?, must_change_password = 0 WHERE id = ? AND role = 'ADMIN'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, newPassword);
            pstmt.setInt(2, adminId);
            return pstmt.executeUpdate() > 0;

        } catch (SQLException e) {
            System.err.println("AdminDAO: 修改管理员密码失败 - " + e.getMessage());
            return false;
        }
    }

    /** 普通用户总数（不含管理员） */
    public int countUsers() {
        return queryInt("SELECT COUNT(*) FROM users WHERE role = 'USER'", null);
    }

    /** 商品总数 */
    public int countProducts() {
        return queryInt("SELECT COUNT(*) FROM products", null);
    }

    /** 订单总数 */
    public int countOrders() {
        return queryInt("SELECT COUNT(*) FROM orders", null);
    }

    /** 待付款订单数 */
    public int countPendingOrders() {
        return queryInt("SELECT COUNT(*) FROM orders WHERE status = 'pending'", null);
    }

    /** 累计销售额（已取消订单不计入） */
    public BigDecimal sumTotalSales() {
        return queryDecimal("SELECT COALESCE(SUM(total_amount), 0) FROM orders WHERE status <> 'cancelled'");
    }

    /** 今日销售额（已取消订单不计入） */
    public BigDecimal sumTodaySales() {
        return queryDecimal("SELECT COALESCE(SUM(total_amount), 0) FROM orders " +
                "WHERE status <> 'cancelled' AND DATE(created_at) = CURDATE()");
    }

    /** 最近订单（含下单用户名），用于看板 */
    public List<Map<String, Object>> getRecentOrders(int limit) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT o.id, o.order_number, o.total_amount, o.status, o.created_at, u.username " +
                "FROM orders o LEFT JOIN users u ON o.user_id = u.id " +
                "ORDER BY o.created_at DESC LIMIT ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, limit);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("id", rs.getInt("id"));
                    row.put("orderNumber", rs.getString("order_number"));
                    row.put("totalAmount", rs.getBigDecimal("total_amount"));
                    row.put("status", rs.getString("status"));
                    row.put("createdAt", rs.getTimestamp("created_at"));
                    row.put("username", rs.getString("username"));
                    list.add(row);
                }
            }
        } catch (SQLException e) {
            System.err.println("AdminDAO: 查询最近订单失败 - " + e.getMessage());
        }
        return list;
    }

    /**
     * 最近 N 天销售趋势（按日期聚合订单数与有效销售额，已取消订单不计入）。
     * 返回字段：label（MM-dd）、count（Integer）、amount（BigDecimal）、percent（Integer，用于柱状图高度）
     */
    public List<Map<String, Object>> getSalesTrend(int days) {
        int span = days > 0 ? days : 7;
        SimpleDateFormat keyFormat = new SimpleDateFormat("yyyy-MM-dd");
        SimpleDateFormat labelFormat = new SimpleDateFormat("MM-dd");

        Map<String, Map<String, Object>> bucket = new LinkedHashMap<>();
        Calendar calendar = Calendar.getInstance();
        calendar.add(Calendar.DAY_OF_MONTH, -(span - 1));
        calendar.set(Calendar.HOUR_OF_DAY, 0);
        calendar.set(Calendar.MINUTE, 0);
        calendar.set(Calendar.SECOND, 0);
        calendar.set(Calendar.MILLISECOND, 0);

        for (int i = 0; i < span; i++) {
            String key = keyFormat.format(calendar.getTime());
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("label", labelFormat.format(calendar.getTime()));
            row.put("count", 0);
            row.put("amount", BigDecimal.ZERO);
            row.put("percent", 0);
            bucket.put(key, row);
            calendar.add(Calendar.DAY_OF_MONTH, 1);
        }

        Calendar start = Calendar.getInstance();
        start.add(Calendar.DAY_OF_MONTH, -(span - 1));
        start.set(Calendar.HOUR_OF_DAY, 0);
        start.set(Calendar.MINUTE, 0);
        start.set(Calendar.SECOND, 0);
        start.set(Calendar.MILLISECOND, 0);

        String sql = "SELECT DATE(created_at) AS d, COUNT(*) AS c, COALESCE(SUM(total_amount), 0) AS s " +
                "FROM orders WHERE status <> 'cancelled' AND created_at >= ? GROUP BY DATE(created_at)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setTimestamp(1, new Timestamp(start.getTimeInMillis()));
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    String key = keyFormat.format(rs.getDate("d"));
                    Map<String, Object> row = bucket.get(key);
                    if (row != null) {
                        row.put("count", rs.getInt("c"));
                        row.put("amount", rs.getBigDecimal("s"));
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("AdminDAO: 查询销售趋势失败 - " + e.getMessage());
        }

        // 计算柱状图高度百分比
        BigDecimal max = BigDecimal.ZERO;
        for (Map<String, Object> row : bucket.values()) {
            BigDecimal amount = (BigDecimal) row.get("amount");
            if (amount != null && amount.compareTo(max) > 0) {
                max = amount;
            }
        }
        for (Map<String, Object> row : bucket.values()) {
            BigDecimal amount = (BigDecimal) row.get("amount");
            int percent = 0;
            if (max.compareTo(BigDecimal.ZERO) > 0 && amount != null) {
                percent = amount.multiply(new BigDecimal(100))
                        .divide(max, 0, BigDecimal.ROUND_HALF_UP).intValue();
                if (percent < 2 && amount.compareTo(BigDecimal.ZERO) > 0) {
                    percent = 2;
                }
            }
            row.put("percent", percent);
        }

        return new ArrayList<>(bucket.values());
    }

    private int queryInt(String sql, String param) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            if (param != null) {
                pstmt.setString(1, param);
            }
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("AdminDAO: 统计查询失败 - " + e.getMessage());
        }
        return 0;
    }

    private BigDecimal queryDecimal(String sql) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                BigDecimal value = rs.getBigDecimal(1);
                return value == null ? BigDecimal.ZERO : value;
            }
        } catch (SQLException e) {
            System.err.println("AdminDAO: 金额统计失败 - " + e.getMessage());
        }
        return BigDecimal.ZERO;
    }
}
