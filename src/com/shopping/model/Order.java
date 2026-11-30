package com.shopping.model;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.List;

public class Order {
    private int id;
    private String orderNumber;
    private int userId;
    private BigDecimal totalAmount;
    private String status;
    private String shippingAddress;
    private String paymentMethod; // 添加支付方式字段
    private Timestamp createdAt;
    private Timestamp updatedAt;
    private List<OrderItem> orderItems;
    // 后台展示用：下单用户名（仅查询时联表填充，不参与前台业务）
    private String username;

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getOrderNumber() { return orderNumber; }
    public void setOrderNumber(String orderNumber) { this.orderNumber = orderNumber; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public BigDecimal getTotalAmount() { return totalAmount; }
    public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getShippingAddress() { return shippingAddress; }
    public void setShippingAddress(String shippingAddress) { this.shippingAddress = shippingAddress; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public List<OrderItem> getOrderItems() { return orderItems; }
    public void setOrderItems(List<OrderItem> orderItems) { this.orderItems = orderItems; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    // 状态文本显示
    public String getStatusText() {
        switch (status) {
            case "pending": return "待处理";
            case "processing": return "已处理";
            case "shipped": return "已发货";
            case "delivered": return "已完成";
            case "cancelled": return "已取消";
            default: return status;
        }
    }

    // 后台状态文本显示（沿用数据库已有状态值，仅做更贴近业务的中文映射）
    public String getAdminStatusText() {
        if (status == null) return "未知";
        switch (status) {
            case "pending": return "待付款";
            case "processing": return "待发货";
            case "shipped": return "已发货";
            case "delivered": return "已完成";
            case "cancelled": return "已取消";
            default: return status;
        }
    }

    // 后台状态标签样式类
    public String getStatusCssClass() {
        if (status == null) return "status-default";
        switch (status) {
            case "pending": return "status-pending";
            case "processing": return "status-processing";
            case "shipped": return "status-shipped";
            case "delivered": return "status-delivered";
            case "cancelled": return "status-cancelled";
            default: return "status-default";
        }
    }

    // 支付方式文本显示
    public String getPaymentMethodText() {
        if (paymentMethod == null) return "未指定";
        switch (paymentMethod) {
            case "alipay": return "支付宝";
            case "wechat": return "微信支付";
            case "unionpay": return "银联支付";
            default: return paymentMethod;
        }
    }

    // 是否可以取消订单
    public boolean canCancel() {
        // 待支付和处理中的订单都可以取消
        return "pending".equals(status) || "processing".equals(status);
    }
}