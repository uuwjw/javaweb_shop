<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    // 统一编码
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");
    response.setContentType("text/html;charset=UTF-8");
    
    // 校验用户是否登录
    if (session.getAttribute("userId") == null) {
        String redirectUrl = "order?action=detail&id=" + request.getParameter("id");
        response.sendRedirect("login.jsp?redirect=" + java.net.URLEncoder.encode(redirectUrl, "UTF-8"));
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>订单详情 - ShopOnline</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/theme.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        /* 全局容器 */
        .order-detail-container {
            max-width: 1200px;
            margin: 20px auto;
            padding: 0 20px;
        }
        
        /* 页面头部 */
        .order-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #eee;
            padding-bottom: 10px;
            margin-bottom: 20px;
        }
        
        /* 订单卡片 */
        .order-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            margin-bottom: 20px;
            overflow: hidden;
        }
        
        /* 订单头部（订单号、状态） */
        .order-card-header {
            padding: 15px 20px;
            background: #f8f9fa;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .order-number {
            font-weight: bold;
            color: #333;
        }
        
        .order-date {
            color: #666;
            font-size: 14px;
            margin-left: 15px;
        }
        
        /* 状态徽章 */
        .status-badge {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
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
        
        /* 订单内容区域 */
        .order-card-body {
            padding: 20px;
        }
        
        /* 订单信息 */
        .order-info {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 20px;
        }
        
        .info-group {
            margin-bottom: 15px;
        }
        
        .info-group label {
            display: block;
            font-weight: bold;
            margin-bottom: 5px;
            color: #333;
        }
        
        .info-group span {
            display: block;
            padding: 8px 12px;
            background: #f8f9fa;
            border-radius: 4px;
            border: 1px solid #eee;
        }
        
        /* 订单商品列表 */
        .order-items {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 15px;
        }
        
        .order-items th {
            background: #f8f9fa;
            padding: 10px;
            text-align: left;
            font-weight: bold;
            font-size: 14px;
        }
        
        .order-items td {
            padding: 10px;
            border-bottom: 1px solid #eee;
            font-size: 14px;
        }
        
        .item-image {
            width: 60px;
            height: 60px;
        }
        
        .item-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 4px;
        }
        
        /* 订单合计 */
        .order-summary {
            text-align: right;
            font-size: 16px;
            font-weight: bold;
            color: #ff6b6b;
            margin-bottom: 15px;
        }
        
        /* 订单操作按钮 */
        .order-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            flex-wrap: wrap;
        }
        
        .btn {
            padding: 8px 16px;
            border: none;
            border-radius: 4px;
            font-size: 14px;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }
        
        .btn-primary {
            background: #1890ff;
            color: white;
        }
        
        .btn-danger {
            background: #ff4d4f;
            color: white;
        }
        
        .btn-secondary {
            background: #f5f5f5;
            color: #666;
        }
        
        .btn-success {
            background: #52c41a;
            color: white;
        }
        
        .btn-disabled {
            background: #e5e5e5;
            color: #999;
            cursor: not-allowed;
        }
        
        /* 响应式适配 */
        @media (max-width: 768px) {
            .order-info {
                grid-template-columns: 1fr;
            }
            
            .order-actions {
                flex-direction: column;
            }
            
            .order-actions .btn {
                width: 100%;
                text-align: center;
            }
        }
    </style>
</head>
<body>
    <!-- 顶部导航栏（复用购物车/首页导航） -->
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

    <div class="order-detail-container">
        <div class="order-header">
            <h1><i class="fas fa-file-invoice"></i> 订单详情</h1>
            <a href="order?action=list" class="btn btn-secondary">
                <i class="fas fa-arrow-left"></i> 返回订单列表
            </a>
        </div>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-error">
                <i class="fas fa-exclamation-circle"></i> ${errorMessage}
            </div>
        </c:if>
        
        <c:if test="${not empty successMessage}">
            <div class="alert alert-success">
                <i class="fas fa-check-circle"></i> ${successMessage}
            </div>
        </c:if>
        
        <c:if test="${not empty param.success}">
            <c:choose>
                <c:when test="${param.success eq '1'}">
                    <div class="alert alert-success">
                        <i class="fas fa-check-circle"></i> 订单取消成功！
                    </div>
                </c:when>
                <c:when test="${param.success eq '2'}">
                    <div class="alert alert-success">
                        <i class="fas fa-check-circle"></i> 支付处理成功！
                    </div>
                </c:when>
                <c:when test="${param.success eq '3'}">
                    <div class="alert alert-success">
                        <i class="fas fa-check-circle"></i> 订单信息更新成功！
                    </div>
                </c:when>
            </c:choose>
        </c:if>
        
        <c:if test="${not empty order}">
            <div class="order-card">
                <div class="order-card-header">
                    <div>
                        <span class="order-number">订单号: ${order.orderNumber}</span>
                        <span class="order-date">
                            下单时间: <fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm:ss" />
                        </span>
                    </div>
                    <span class="status-badge status-${order.status}">
                        ${order.statusText}
                    </span>
                </div>

                <div class="order-card-body">
                    <div class="order-info">
                        <div class="info-group">
                            <label>收货人</label>
                            <span>${user.username}</span>
                        </div>
                        
                        <div class="info-group">
                            <label>联系电话</label>
                            <span>${user.phone != null ? user.phone : '未填写'}</span>
                        </div>
                        
                        <div class="info-group">
                            <label>收货地址</label>
                            <span>${order.shippingAddress}</span>
                        </div>
                        
                        <div class="info-group">
                            <label>支付方式</label>
                            <span>${order.paymentMethodText}</span>
                        </div>
                        
                        <div class="info-group">
                            <label>订单状态</label>
                            <span class="status-badge status-${order.status}">${order.statusText}</span>
                        </div>
                    </div>

                    <table class="order-items">
                        <thead>
                            <tr>
                                <th width="80">商品图片</th>
                                <th>商品名称</th>
                                <th width="100">单价</th>
                                <th width="80">数量</th>
                                <th width="100">小计</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${orderItems}">
                                <tr>
                                    <td class="item-image">
                                        <img src="images/${empty item.product.imageUrl ? 'shopping_cart.jpg' : item.product.imageUrl}" 
                                             alt="${item.productName}" 
                                             onerror="this.src='images/shopping_cart.jpg'">
                                    </td>
                                    <td>${item.productName}</td>
                                    <td>¥<fmt:formatNumber value="${item.price}" pattern="#,##0.00"/></td>
                                    <td>${item.quantity}</td>
                                    <td>¥<fmt:formatNumber value="${item.totalPrice}" pattern="#,##0.00"/></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>

                    <div class="order-summary">
                        订单总额: ¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/>
                    </div>

                    <div class="order-actions">
                        <c:choose>
                            <c:when test="${order.canCancel()}">
                                <a href="order?action=cancel&id=${order.id}" 
                                   class="btn btn-danger" 
                                   onclick="return confirm('确定要取消订单【${order.orderNumber}】吗？')">
                                    <i class="fas fa-times"></i> 取消订单
                                </a>
                                
                                <a href="order?action=pay&id=${order.id}" 
                                   class="btn btn-success">
                                    <i class="fas fa-credit-card"></i> 立即支付
                                </a>
                            </c:when>
                            <c:when test="${order.status eq 'processing'}">
                                <span class="btn btn-disabled">
                                    <i class="fas fa-credit-card"></i> 已支付
                                </span>
                            </c:when>
                            <c:when test="${order.status eq 'cancelled'}">
                                <span class="btn btn-disabled">
                                    <i class="fas fa-times"></i> 已取消
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="btn btn-disabled">
                                    <i class="fas fa-check"></i> 已完成
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </c:if>
    </div>

    <script>
        // 页面加载时初始化
        window.onload = function() {
            console.log('订单详情页面加载完成');
            
            // 检查是否有支付成功的参数
            const urlParams = new URLSearchParams(window.location.search);
            const success = urlParams.get('success');
            const paymentSuccess = urlParams.get('paymentSuccess');
            
            console.log('URL参数中的success值:', success);
            console.log('URL参数中的paymentSuccess值:', paymentSuccess);
            
            if (success === '2' || paymentSuccess === 'true') {
                // 显示支付成功的弹窗
                alert('支付成功！');
            }
        };
    </script>
</body>
</html>