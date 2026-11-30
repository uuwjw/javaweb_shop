package com.shopping.model;

import java.math.BigDecimal;

public class Product {
    private int id;
    private String name;
    private String description;
    private BigDecimal price;
    private int stock;
    private String category;
    private String imageUrl;
    private java.sql.Timestamp createdAt;
    
    // 构造方法
    public Product() {
        super();
    }
    
    // 新增：带double参数的构造方法
    public Product(String name, String description, double price, int stock, String category, String imageUrl) {
        this.name = name;
        this.description = description;
        this.price = BigDecimal.valueOf(price);
        this.stock = stock;
        this.category = category;
        this.imageUrl = imageUrl;
    }
    
    
    public Product(String name, String description, BigDecimal price, int stock, String category, String imageUrl) {
        this.name = name;
        this.description = description;
        this.price = price;
        this.stock = stock;
        this.category = category;
        this.imageUrl = imageUrl;
    }
    
    // Getter 和 Setter 方法
    public int getId() {
        return id;
    }
    
    public void setId(int id) {
        this.id = id;
    }
    
    public String getName() {
        return name;
    }
    
    public void setName(String name) {
        this.name = name;
    }
    
    public String getDescription() {
        return description;
    }
    
    public void setDescription(String description) {
        this.description = description;
    }
    
    public BigDecimal getPrice() {
        return price;
    }
    
    // setPrice方法
    public void setPrice(BigDecimal price) {
        this.price = price;
    }
    
    //接受double参数的setPrice方法
    public void setPrice(double price) {
        this.price = BigDecimal.valueOf(price);
    }
    
    //接受String参数的setPrice方法
    public void setPrice(String price) {
        if (price != null && !price.trim().isEmpty()) {
            this.price = new BigDecimal(price.trim());
        }
    }
    
    // 为了便于在JSP中使用，添加一个返回double类型的方法
    public double getPriceDouble() {
        return price != null ? price.doubleValue() : 0.0;
    }
    
    // 获取格式化后的价格字符串
    public String getFormattedPrice() {
        if (price != null) {
            return String.format("¥%.2f", price.doubleValue());
        }
        return "¥0.00";
    }
    
    public int getStock() {
        return stock;
    }
    
    public void setStock(int stock) {
        this.stock = stock;
    }
    
    public String getCategory() {
        return category;
    }
    
    public void setCategory(String category) {
        this.category = category;
    }
    
    public String getImageUrl() {
        return imageUrl;
    }
    
    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }
    
    public java.sql.Timestamp getCreatedAt() {
        return createdAt;
    }
    
    public void setCreatedAt(java.sql.Timestamp createdAt) {
        this.createdAt = createdAt;
    }
    
    // 重写toString方法，便于调试
    @Override
    public String toString() {
        return "Product [id=" + id + ", name=" + name + ", price=" + price + ", stock=" + stock + "]";
    }
    
    // 判断商品是否有库存
    public boolean isInStock() {
        return stock > 0;
    }
    
    // 获取库存状态描述
    public String getStockStatus() {
        if (stock > 10) {
            return "库存充足";
        } else if (stock > 0) {
            return "库存紧张";
        } else {
            return "缺货";
        }
    }
    
    // 获取商品图片URL，如果没有则返回默认图片
    public String getSafeImageUrl() {
        if (imageUrl == null || imageUrl.trim().isEmpty()) {
            return "shopping_cart.jpg";
        }
        return imageUrl;
    }
    
    // 检查价格是否有效
    public boolean isValidPrice() {
        return price != null && price.compareTo(BigDecimal.ZERO) > 0;
    }
    
    // 计算折扣价（示例方法）
    public BigDecimal getDiscountedPrice(double discountRate) {
        if (price == null) {
            return BigDecimal.ZERO;
        }
        BigDecimal discount = BigDecimal.ONE.subtract(BigDecimal.valueOf(discountRate));
        return price.multiply(discount).setScale(2, BigDecimal.ROUND_HALF_UP);
    }
}