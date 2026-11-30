package com.shopping.dao;

import com.shopping.model.CartItem;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDAO {

    // 添加到购物车
    public boolean addToCart(CartItem cartItem) {
        String sql = "INSERT INTO cart (user_id, product_id, quantity) VALUES (?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, cartItem.getUserId());
            pstmt.setInt(2, cartItem.getProductId());
            pstmt.setInt(3, cartItem.getQuantity());

            int rows = pstmt.executeUpdate();
            System.out.println("添加到购物车成功，影响行数: " + rows);
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("添加到购物车失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // 增强版 getCartItems 方法（含详细日志）
    public List<CartItem> getCartItems(int userId) {
        List<CartItem> cartItems = new ArrayList<>();
        String sql = "SELECT * FROM cart WHERE user_id = ? ORDER BY added_at DESC";

        System.out.println("CartDAO: 查询购物车，用户ID = " + userId);
        System.out.println("CartDAO: SQL = " + sql);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();

            int count = 0;
            while (rs.next()) {
                count++;
                CartItem cartItem = extractCartItemFromResultSet(rs);
                cartItems.add(cartItem);
                System.out.println("CartDAO: 找到购物车项 - ID: " + cartItem.getId() +
                        ", 商品ID: " + cartItem.getProductId() +
                        ", 数量: " + cartItem.getQuantity());
            }

            System.out.println("CartDAO: 总共找到 " + count + " 个购物车项");

        } catch (SQLException e) {
            System.err.println("CartDAO错误 - 获取购物车项失败: " + e.getMessage());
            e.printStackTrace();
        }

        return cartItems;
    }

    // 根据ID获取购物车项
    public CartItem getCartItemById(int cartId) {
        String sql = "SELECT * FROM cart WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, cartId);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                return extractCartItemFromResultSet(rs);
            }
        } catch (SQLException e) {
            System.err.println("根据ID获取购物车项失败: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }

    // 获取特定商品在购物车中的信息
    public CartItem getCartItem(int userId, int productId) {
        String sql = "SELECT * FROM cart WHERE user_id = ? AND product_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);
            pstmt.setInt(2, productId);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                return extractCartItemFromResultSet(rs);
            }
        } catch (SQLException e) {
            System.err.println("获取特定购物车项失败: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }

    // 更新购物车项数量
    public boolean updateCartItem(CartItem cartItem) {
        String sql = "UPDATE cart SET quantity = ? WHERE id = ? AND user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, cartItem.getQuantity());
            pstmt.setInt(2, cartItem.getId());
            pstmt.setInt(3, cartItem.getUserId());

            int rows = pstmt.executeUpdate();
            System.out.println("更新购物车项成功，影响行数: " + rows);
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("更新购物车项失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // 从购物车删除商品
    public boolean removeCartItem(int cartId, int userId) {
        String sql = "DELETE FROM cart WHERE id = ? AND user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, cartId);
            pstmt.setInt(2, userId);

            int rows = pstmt.executeUpdate();
            System.out.println("删除购物车项成功，影响行数: " + rows);
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("删除购物车项失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // 清空购物车
    public boolean clearCart(int userId) {
        String sql = "DELETE FROM cart WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);

            int rows = pstmt.executeUpdate();
            System.out.println("清空购物车成功，影响行数: " + rows);
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("清空购物车失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // 获取购物车商品数量
    public int getCartItemCount(int userId) {
        String sql = "SELECT SUM(quantity) as total FROM cart WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt("total");
            }
        } catch (SQLException e) {
            System.err.println("获取购物车数量失败: " + e.getMessage());
            e.printStackTrace();
        }
        return 0;
    }

    // 从ResultSet中提取CartItem对象
    private CartItem extractCartItemFromResultSet(ResultSet rs) throws SQLException {
        CartItem cartItem = new CartItem();
        cartItem.setId(rs.getInt("id"));
        cartItem.setUserId(rs.getInt("user_id"));
        cartItem.setProductId(rs.getInt("product_id"));
        cartItem.setQuantity(rs.getInt("quantity"));
        cartItem.setAddedAt(rs.getTimestamp("added_at"));
        return cartItem;
    }
}