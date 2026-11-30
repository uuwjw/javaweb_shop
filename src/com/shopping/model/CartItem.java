package com.shopping.model;

import java.math.BigDecimal;

public class CartItem {
    private int id;
    private int userId;
    private int productId;
    private int quantity;
    private java.sql.Timestamp addedAt;
    
    // 关联的商品信息
    private Product product;
    
    // 新增：小计金额字段（用于手动设置，兼容OrderServlet调用）
    private BigDecimal totalPrice;
    
    // 构造方法
    public CartItem() {
        super();
    }
    
    public CartItem(int userId, int productId, int quantity) {
        this.userId = userId;
        this.productId = productId;
        this.quantity = quantity;
    }
    
    // Getter 和 Setter 方法
    public int getId() {
        return id;
    }
    
    public void setId(int id) {
        this.id = id;
    }
    
    public int getUserId() {
        return userId;
    }
    
    public void setUserId(int userId) {
        this.userId = userId;
    }
    
    public int getProductId() {
        return productId;
    }
    
    public void setProductId(int productId) {
        this.productId = productId;
    }
    
    public int getQuantity() {
        return quantity;
    }
    
    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }
    
    public java.sql.Timestamp getAddedAt() {
        return addedAt;
    }
    
    public void setAddedAt(java.sql.Timestamp addedAt) {
        this.addedAt = addedAt;
    }
    
    public Product getProduct() {
        return product;
    }
    
    public void setProduct(Product product) {
        this.product = product;
    }
    
    // setTotalPrice 方法
    public void setTotalPrice(BigDecimal totalPrice) {
        this.totalPrice = totalPrice;
    }
    
    // 保留原有计算逻辑，优先使用手动设置的totalPrice，否则自动计算
    public BigDecimal getTotalPrice() {
        // 如果手动设置了totalPrice，优先返回
        if (this.totalPrice != null) {
            return this.totalPrice;
        }
        // 否则自动计算
        if (product != null && product.getPrice() != null) {
            return product.getPrice().multiply(new BigDecimal(quantity));
        }
        return BigDecimal.ZERO;
    }
    
    // 获取格式化的总价字符串
    public String getFormattedTotalPrice() {
        return String.format("¥%.2f", getTotalPrice().doubleValue());
    }
    
    // 判断是否超过库存
    public boolean exceedsStock() {
        if (product != null) {
            return quantity > product.getStock();
        }
        return false;
    }
    
    // 获取商品图片URL，如果没有则返回默认图片
    public String getProductImageUrl() {
        if (product != null) {
            return product.getSafeImageUrl();
        }
        return "default-product.jpg";
    }
    
    // 获取商品名称
    public String getProductName() {
        if (product != null) {
            return product.getName();
        }
        return "商品不存在";
    }
    
    // 获取商品单价
    public String getFormattedProductPrice() {
        if (product != null) {
            return product.getFormattedPrice();
        }
        return "¥0.00";
    }
}