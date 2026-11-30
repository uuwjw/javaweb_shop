<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%-- 检查必要的请求属性 --%>
<%
    Object orderObj = request.getAttribute("order");
    if (orderObj == null) {
        out.println("错误：request中没有order对象！");
        return;
    }

    Object orderItemsObj = request.getAttribute("orderItems");
    if (orderItemsObj == null) {
        out.println("错误：request中没有orderItems对象！");
        return;
    }

    // 检查用户是否登录
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp?redirect=order-confirm.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>订单确认 - ShopOnline</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/theme.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        /* 重置默认样式 */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: "Microsoft YaHei", sans-serif;
            background-color: #f5f5f5;
            color: #333;
            line-height: 1.6;
        }

        /* 导航栏样式 */
        .navbar {
            background-color: #fff;
            border-bottom: 1px solid #eee;
            padding: 10px 0;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }

        .nav-container {
            max-width: 1200px;
            margin: 0 auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0 20px;
        }

        .nav-brand a {
            font-size: 24px;
            font-weight: bold;
            color: #1890ff;
            text-decoration: none;
        }

        .nav-search form {
            display: flex;
        }

        .nav-search input {
            padding: 8px 12px;
            border: 1px solid #ddd;
            border-radius: 4px 0 0 4px;
            width: 300px;
        }

        .nav-search button {
            padding: 8px 15px;
            background-color: #1890ff;
            color: white;
            border: none;
            border-radius: 0 4px 4px 0;
            cursor: pointer;
        }

        .nav-menu a {
            color: #666;
            text-decoration: none;
            margin-left: 20px;
            font-size: 14px;
        }

        .nav-menu a:hover {
            color: #1890ff;
        }

        /* 订单确认容器 */
        .order-confirm-container {
            max-width: 1200px;
            margin: 20px auto;
            padding: 0 20px;
        }

        /* 订单头部 */
        .order-header {
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            text-align: center;
            margin-bottom: 20px;
        }

        .order-success {
            color: #52c41a;
            font-size: 24px;
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .order-success i {
            margin-right: 10px;
        }

        .order-number {
            font-size: 18px;
            color: #666;
            margin-bottom: 10px;
        }

        .order-status {
            margin-top: 10px;
        }

        /* 状态标签 */
        .status-badge {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 4px;
            font-size: 14px;
            font-weight: bold;
        }

        .status-pending {
            background: #fff7e6;
            color: #fa8c16;
        }

        .status-processing {
            background: #e6f7ff;
            color: #1890ff;
        }

        .status-shipped {
            background: #f6ffed;
            color: #52c41a;
        }

        .status-delivered {
            background: #f6ffed;
            color: #52c41a;
        }

        .status-cancelled {
            background: #fff1f0;
            color: #ff4d4f;
        }

        /* 订单详情 */
        .order-details {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            padding: 20px;
            margin-bottom: 20px;
        }

        /* 订单部分 */
        .order-section {
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 1px solid #eee;
        }

        .order-section:last-child {
            border-bottom: none;
            margin-bottom: 0;
            padding-bottom: 0;
        }

        /* 部分标题 */
        .section-title {
            font-size: 18px;
            margin-bottom: 15px;
            color: #333;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        /* 部分内容 */
        .section-content {
            padding-left: 10px;
        }

        .section-content p {
            margin-bottom: 8px;
            color: #666;
        }

        /* 取消订单链接 */
        .cancel-order-link {
            color: #ff4d4f;
            font-size: 14px;
            text-decoration: none;
            display: flex;
            align-items: center;
        }

        .cancel-order-link i {
            margin-right: 5px;
        }

        .cancel-order-link:hover {
            text-decoration: underline;
        }

        /* 商品表格 */
        .order-items {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }

        .order-items th {
            background: #f8f9fa;
            padding: 12px;
            text-align: left;
            font-weight: bold;
            color: #333;
            border-bottom: 2px solid #eee;
        }

        .order-items td {
            padding: 12px;
            border-bottom: 1px solid #eee;
            color: #666;
        }

        .order-items tr:last-child td {
            border-bottom: none;
        }

        /* 价格列 */
        .order-items th:nth-child(2),
        .order-items th:nth-child(4),
        .order-items td:nth-child(2),
        .order-items td:nth-child(4) {
            text-align: right;
        }

        /* 数量列 */
        .order-items th:nth-child(3),
        .order-items td:nth-child(3) {
            text-align: center;
        }

        /* 订单汇总 */
        .order-summary {
            text-align: right;
            margin-top: 20px;
        }

        .summary-row {
            display: inline-block;
            text-align: right;
            min-width: 300px;
        }

        .summary-row p {
            margin-bottom: 8px;
            color: #666;
        }

        .summary-total {
            font-size: 20px;
            font-weight: bold;
            color: #ff6b6b;
            margin-top: 10px;
            padding-top: 10px;
            border-top: 1px solid #eee;
        }

        /* 订单进度 */
        .order-timeline {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            padding: 20px;
            margin-bottom: 20px;
        }

        .order-timeline h3 {
            font-size: 18px;
            margin-bottom: 15px;
            color: #333;
        }

        .timeline-item {
            display: flex;
            margin-bottom: 15px;
            padding-bottom: 15px;
            border-bottom: 1px solid #eee;
        }

        .timeline-item:last-child {
            border-bottom: none;
            margin-bottom: 0;
            padding-bottom: 0;
        }

        .timeline-time {
            width: 150px;
            color: #666;
            font-size: 14px;
        }

        .timeline-content {
            flex: 1;
            padding-left: 20px;
        }

        .timeline-content strong {
            color: #333;
        }

        .timeline-content p {
            color: #666;
            margin-top: 5px;
            font-size: 14px;
        }

        /* 订单操作 */
        .order-actions {
            text-align: center;
            margin-top: 30px;
        }

        .btn-primary, .btn-secondary {
            padding: 12px 30px;
            border: none;
            border-radius: 4px;
            font-size: 16px;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
            margin: 0 10px;
            transition: all 0.3s ease;
        }

        .btn-primary {
            background: #1890ff;
            color: white;
        }

        .btn-primary:hover {
            background: #40a9ff;
        }

        .btn-secondary {
            background: #f5f5f5;
            color: #666;
            border: 1px solid #ddd;
        }

        .btn-secondary:hover {
            background: #e8e8e8;
        }
    </style>
</head>
<body>
<!-- 顶部导航栏 -->
<nav class="navbar">
    <div class="nav-container">
        <div class="nav-brand">
            <a href="index.jsp">ShopOnline</a>
        </div>
        <div class="nav-search">
            <form action="product" method="get">
                <input type="hidden" name="action" value="search">
                <input type="text" name="keyword" placeholder="搜索商品...">
                <button type="submit"><i class="fas fa-search"></i></button>
            </form>
        </div>
        <div class="nav-menu">
            <a href="index.jsp"><i class="fas fa-home"></i> 首页</a>
            <a href="product?action=list"><i class="fas fa-shopping-bag"></i> 所有商品</a>
            <a href="cart"><i class="fas fa-shopping-cart"></i> 购物车</a>
            <a href="order"><i class="fas fa-file-invoice"></i> 我的订单</a>
            <% if (session.getAttribute("user") != null) { %>
                <div class="user-dropdown">
                    <a href="user" class="user-link">
                        <i class="fas fa-user"></i> 个人中心 (<%= session.getAttribute("username") %>)
                    </a>
                </div>
                <a href="user?action=logout"><i class="fas fa-sign-out-alt"></i> 退出</a>
            <% } else { %>
                <a href="login.jsp"><i class="fas fa-sign-in-alt"></i> 登录</a>
                <a href="register.jsp"><i class="fas fa-user-plus"></i> 注册</a>
            <% } %>
        </div>
    </div>
</nav>

<div class="order-confirm-container">
    <div class="order-header">
        <div class="order-success">
            <i class="fas fa-check-circle"></i> 订单提交成功！
        </div>
        <div class="order-number">
            订单号: <strong>${order.orderNumber}</strong>
        </div>
        <div class="order-status">
                <span class="status-badge status-${order.status}">
                    ${order.statusText}
                </span>
        </div>
    </div>

    <div class="order-details">
        <div class="order-section">
            <div class="section-title">
                <span>收货信息</span>
                <c:if test="${order.canCancel()}">
                    <a href="order?action=cancel&id=${order.id}" class="cancel-order-link">
                        <i class="fas fa-times"></i> 取消订单
                    </a>
                </c:if>
            </div>
            <div class="section-content">
                <p><strong>收货人:</strong> ${user.username}</p>
                <p><strong>联系电话:</strong> ${user.phone}</p>
                <p><strong>收货地址:</strong> ${order.shippingAddress}</p>
                <p><strong>订单时间:</strong> <fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm:ss" /></p>
            </div>
        </div>

        <div class="order-section">
            <div class="section-title">商品清单</div>
            <table class="order-items">
                <thead>
                <tr>
                    <th>商品名称</th>
                    <th>单价</th>
                    <th>数量</th>
                    <th>小计</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="item" items="${orderItems}">
                    <tr>
                        <td>${item.productName}</td>
                        <td>¥<fmt:formatNumber value="${item.price}" pattern="#0.00"/></td>
                        <td>${item.quantity}</td>
                        <td>¥<fmt:formatNumber value="${item.totalPrice}" pattern="#0.00"/></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>

        <div class="order-section">
            <div class="order-summary">
                <div class="summary-row">
                    <p>商品总价: ¥<fmt:formatNumber value="${order.totalAmount}" pattern="#0.00"/></p>
                    <p>运费: ¥0.00</p>
                    <p class="summary-total">应付总额: ¥<fmt:formatNumber value="${order.totalAmount}" pattern="#0.00"/></p>
                </div>
            </div>
        </div>
    </div>

    <div class="order-timeline">
        <h3>订单进度</h3>
        <div class="timeline-item">
            <div class="timeline-time">
                <fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm:ss" />
            </div>
            <div class="timeline-content">
                <strong>订单创建</strong>
                <p>您的订单已提交，等待处理</p>
            </div>
        </div>
        <c:if test="${order.status != 'pending'}">
            <div class="timeline-item">
                <div class="timeline-time">
                    <fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm:ss" />
                </div>
                <div class="timeline-content">
                    <strong>订单处理中</strong>
                    <p>商家正在处理您的订单</p>
                </div>
            </div>
        </c:if>
    </div>

    <div class="order-actions">
        <a href="index.jsp" class="btn-primary">
            <i class="fas fa-home"></i> 返回首页
        </a>
        <a href="order?action=view&id=${order.id}" class="btn-secondary">
            <i class="fas fa-file-alt"></i> 查看订单详情
        </a>
    </div>
</div>

<script>
    // 根据订单状态设置样式
    function updateStatusBadge() {
        var status = '${order.status}';
        var badge = document.querySelector('.status-badge');
        if (badge) {
            badge.className = 'status-badge status-' + status;
        }
    }

    // 页面加载时更新
    window.onload = function() {
        updateStatusBadge();
    };
</script>
</body>
</html>