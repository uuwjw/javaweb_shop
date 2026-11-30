package com.shopping.dao;

import com.shopping.model.Product;
import java.sql.*;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {

    // 获取所有商品
    public List<Product> getAllProducts() {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT * FROM products ORDER BY created_at DESC";

        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                Product product = extractProductFromResultSet(rs);
                products.add(product);
            }
        } catch (SQLException e) {
            System.err.println("获取所有商品失败：" + e.getMessage());
            e.printStackTrace();
        }
        return products;
    }

    // 根据ID获取商品
    public Product getProductById(int id) {
        String sql = "SELECT * FROM products WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, id);
            try (ResultSet rs = pstmt.executeQuery()) { // 嵌套try-with-resources确保rs关闭
                if (rs.next()) {
                    return extractProductFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("根据ID获取商品失败，ID：" + id + "，错误：" + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }

    // 原单参数：根据分类获取商品
    public List<Product> getProductsByCategory(String category) {
        List<Product> products = new ArrayList<>();
        if (category == null || category.trim().isEmpty()) {
            return products; // 空值校验，避免SQL异常
        }
        String sql = "SELECT * FROM products WHERE category = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, category);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    products.add(extractProductFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("根据分类获取商品失败，分类：" + category + "，错误：" + e.getMessage());
            e.printStackTrace();
        }
        return products;
    }

    // 新增双参数方法：按分类+关键词搜索商品（解决undefined错误）
    public List<Product> searchProductsByCategory(String category, String keyword) {
        List<Product> products = new ArrayList<>();
        if (category == null || category.trim().isEmpty() || keyword == null) {
            return products; // 空值校验
        }
        // 同时匹配分类和关键词（名称/描述）
        String sql = "SELECT * FROM products WHERE category = ? AND (name LIKE ? OR description LIKE ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, category);
            pstmt.setString(2, "%" + keyword + "%");
            pstmt.setString(3, "%" + keyword + "%");
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    products.add(extractProductFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("按分类+关键词搜索商品失败，分类：" + category + "，关键词：" + keyword + "，错误：" + e.getMessage());
            e.printStackTrace();
        }
        return products;
    }

    // 原关键词搜索商品
    public List<Product> searchProducts(String keyword) {
        List<Product> products = new ArrayList<>();
        if (keyword == null || keyword.trim().isEmpty()) {
            return products; // 空值校验
        }
        String sql = "SELECT * FROM products WHERE name LIKE ? OR description LIKE ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, "%" + keyword + "%");
            pstmt.setString(2, "%" + keyword + "%");
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    products.add(extractProductFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("关键词搜索商品失败，关键词：" + keyword + "，错误：" + e.getMessage());
            e.printStackTrace();
        }
        return products;
    }

    // 添加商品
    public boolean addProduct(Product product) {
        if (product == null) {
            return false; // 空对象校验
        }
        String sql = "INSERT INTO products (name, description, price, stock, category, image_url) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, product.getName());
            pstmt.setString(2, product.getDescription());
            pstmt.setBigDecimal(3, product.getPrice());
            pstmt.setInt(4, product.getStock());
            pstmt.setString(5, product.getCategory());
            pstmt.setString(6, product.getImageUrl());

            int rows = pstmt.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("添加商品失败，商品名称：" + product.getName() + "，错误：" + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // 更新商品
    public boolean updateProduct(Product product) {
        if (product == null || product.getId() <= 0) {
            return false; // 空对象/无效ID校验
        }
        String sql = "UPDATE products SET name = ?, description = ?, price = ?, stock = ?, category = ?, image_url = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, product.getName());
            pstmt.setString(2, product.getDescription());
            pstmt.setBigDecimal(3, product.getPrice());
            pstmt.setInt(4, product.getStock());
            pstmt.setString(5, product.getCategory());
            pstmt.setString(6, product.getImageUrl());
            pstmt.setInt(7, product.getId());

            int rows = pstmt.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("更新商品失败，商品ID：" + product.getId() + "，错误：" + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // 删除商品
    public boolean deleteProduct(int id) {
        if (id <= 0) {
            return false; // 无效ID校验
        }
        String sql = "DELETE FROM products WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, id);
            int rows = pstmt.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("删除商品失败，商品ID：" + id + "，错误：" + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // 更新商品库存
    public boolean updateStock(int productId, int quantity) {
        if (productId <= 0 || quantity < 0) {
            return false; // 无效参数校验
        }
        String sql = "UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, quantity);
            pstmt.setInt(2, productId);
            pstmt.setInt(3, quantity);

            int rows = pstmt.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("更新商品库存失败，商品ID：" + productId + "，扣减数量：" + quantity + "，错误：" + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // ==================== 管理员模块扩展：商品查询 ====================

    /** 所有商品分类（去重） */
    public List<String> getAllCategories() {
        List<String> categories = new ArrayList<>();
        String sql = "SELECT DISTINCT category FROM products WHERE category IS NOT NULL AND category <> '' ORDER BY category";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                categories.add(rs.getString(1));
            }
        } catch (SQLException e) {
            System.err.println("查询商品分类失败：" + e.getMessage());
        }
        return categories;
    }

    /** 商品总数 */
    public int countProducts() {
        String sql = "SELECT COUNT(*) FROM products";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("统计商品总数失败：" + e.getMessage());
        }
        return 0;
    }

    /** 低库存商品数（库存小于阈值，含 0） */
    public int countLowStock(int threshold) {
        String sql = "SELECT COUNT(*) FROM products WHERE stock < ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, threshold);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("统计低库存商品失败：" + e.getMessage());
        }
        return 0;
    }

    /** 低库存商品列表 */
    public List<Product> getLowStockProducts(int threshold, int limit) {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE stock < ? ORDER BY stock ASC, id ASC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, threshold);
            pstmt.setInt(2, limit);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    products.add(extractProductFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("查询低库存商品失败：" + e.getMessage());
        }
        return products;
    }

    /**
     * 后台商品列表查询（关键词 + 分类 + 库存/价格排序 + 分页）
     */
    public List<Product> searchProductsForAdmin(String keyword, String category, String sort,
                                                int offset, int limit) {
        List<Product> products = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM products WHERE 1 = 1");
        List<Object> params = new ArrayList<>();

        appendAdminFilters(sql, params, keyword, category);
        sql.append(" ORDER BY ").append(resolveAdminSort(sort)).append(" LIMIT ? OFFSET ?");
        params.add(limit);
        params.add(offset);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            bindParams(pstmt, params);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    products.add(extractProductFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("后台查询商品列表失败：" + e.getMessage());
        }
        return products;
    }

    /** 后台商品总数（与列表筛选条件一致） */
    public int countProductsForAdmin(String keyword, String category) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM products WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        appendAdminFilters(sql, params, keyword, category);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            bindParams(pstmt, params);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("后台统计商品数量失败：" + e.getMessage());
        }
        return 0;
    }

    /** 商品被订单明细 / 购物车引用的总次数 */
    public int countProductReferences(int productId) {
        String sql = "SELECT (SELECT COUNT(*) FROM order_items WHERE product_id = ?) + "
                + "(SELECT COUNT(*) FROM cart WHERE product_id = ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, productId);
            pstmt.setInt(2, productId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("检查商品引用失败：" + e.getMessage());
        }
        return 0;
    }

    private void appendAdminFilters(StringBuilder sql, List<Object> params, String keyword, String category) {
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (name LIKE ? OR description LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
        }
        if (category != null && !category.trim().isEmpty()) {
            sql.append(" AND category = ?");
            params.add(category.trim());
        }
    }

    private String resolveAdminSort(String sort) {
        if (sort == null) {
            return "created_at DESC, id DESC";
        }
        switch (sort) {
            case "stock_asc":
                return "stock ASC, id DESC";
            case "stock_desc":
                return "stock DESC, id DESC";
            case "price_asc":
                return "price ASC, id DESC";
            case "price_desc":
                return "price DESC, id DESC";
            case "newest":
            default:
                return "created_at DESC, id DESC";
        }
    }

    private void bindParams(PreparedStatement pstmt, List<Object> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            Object value = params.get(i);
            if (value instanceof Integer) {
                pstmt.setInt(i + 1, (Integer) value);
            } else {
                pstmt.setString(i + 1, String.valueOf(value));
            }
        }
    }

    // 从ResultSet中提取Product对象
    private Product extractProductFromResultSet(ResultSet rs) throws SQLException {
        Product product = new Product();
        product.setId(rs.getInt("id"));
        product.setName(rs.getString("name"));
        product.setDescription(rs.getString("description"));

        // 获取BigDecimal类型的价格，处理NULL值
        BigDecimal price = rs.getBigDecimal("price");
        product.setPrice(price == null ? BigDecimal.ZERO : price);

        product.setStock(rs.getInt("stock"));
        product.setCategory(rs.getString("category"));
        product.setImageUrl(rs.getString("image_url"));
        product.setCreatedAt(rs.getTimestamp("created_at"));
        return product;
    }
}