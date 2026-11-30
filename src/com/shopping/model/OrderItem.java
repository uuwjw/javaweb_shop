package com.shopping.model;

import java.math.BigDecimal;

public class OrderItem {
    private int id;
    private int orderId;
    private int productId;
    private String productName;
    private BigDecimal price;
    private int quantity;
    private BigDecimal totalPrice;
    //关联 Product 对象（适配 Servlet 中 setProduct 调用）
    private Product product;

    // 空构造方法
    public OrderItem() {}

    // 便捷构造方法（可选，便于快速创建对象）
    public OrderItem(int orderId, int productId, String productName, BigDecimal price, int quantity) {
        this.orderId = orderId;
        this.productId = productId;
        this.productName = productName;
        this.price = price;
        this.quantity = quantity;
        // 注意：totalPrice由数据库生成列自动计算，不在这里手动设置
    }


    public int getId() {
        return id;
    }
    public void setId(int id) {
        this.id = id;
    }

    public int getOrderId() {
        return orderId;
    }
    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getProductId() {
        return productId;
    }
    public void setProductId(int productId) {
        this.productId = productId;
    }

    public String getProductName() {
        return productName;
    }
    public void setProductName(String productName) {
        this.productName = productName;
    }

    public BigDecimal getPrice() {
        return price;
    }
    public void setPrice(BigDecimal price) {
        this.price = price;
        // 注意：totalPrice由数据库生成列自动计算，不在这里手动设置
    }

    public int getQuantity() {
        return quantity;
    }
    public void setQuantity(int quantity) {
        this.quantity = quantity;
        // 注意：totalPrice由数据库生成列自动计算，不在这里手动设置
    }

    public BigDecimal getTotalPrice() {
        return totalPrice;
    }
    public void setTotalPrice(BigDecimal totalPrice) {
        this.totalPrice = totalPrice;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
        if (product != null) {
            this.productId = product.getId();
            this.productName = product.getName();
            this.price = product.getPrice();
            // 注意：totalPrice由数据库生成列自动计算，不需要在这里手动设置
        }
    }
}