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
        // 修复：重定向URL编码，避免参数解析错误
        String redirectUrl = "order?action=list";
        response.sendRedirect("login.jsp?redirect=" + java.net.URLEncoder.encode(redirectUrl, "UTF-8"));
        return;
    }
    
    // 调试：检查订单数据
    System.out.println("order-list.jsp: 用户ID = " + session.getAttribute("userId"));
    System.out.println("order-list.jsp: 订单数据 = " + request.getAttribute("orders"));
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的订单 - ShopOnline</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/theme.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        /* 全局容器 */
        .order-list-container {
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
        
        /* 订单列表样式 */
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
        
        .btn-disabled {
            background: #e5e5e5;
            color: #999;
            cursor: not-allowed;
        }
        
        /* 空订单样式 */
        .empty-orders {
            text-align: center;
            padding: 50px 0;
        }
        
        .empty-orders img {
            width: 200px;
            height: 200px;
            margin-bottom: 20px;
        }
        
        /* 成功/错误提示 */
        .alert {
            padding: 12px 16px;
            margin-bottom: 20px;
            border-radius: 4px;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: opacity 0.3s ease;
        }
        
        .alert-success {
            background: #f6ffed;
            border: 1px solid #b7eb8f;
            color: #52c41a;
        }
        
        .alert-error {
            background: #fff2f0;
            border: 1px solid #ffccc7;
            color: #ff4d4f;
        }
        
        /* 提示框关闭按钮 */
        .alert-close {
            float: right;
            font-size: 24px;
            font-weight: bold;
            line-height: 1;
            color: white;
            text-shadow: 0 1px 0 #fff;
            opacity: 0.7;
            background: transparent;
            border: none;
            cursor: pointer;
            padding: 0;
            width: 24px;
            height: 24px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .alert-close:hover {
            opacity: 1;
        }
        
        /* 淡出动画效果 */
        .alert {
            transition: opacity 0.3s ease;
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

    <div class="order-list-container">
        <div class="order-header">
            <h1><i class="fas fa-file-invoice"></i> 我的订单</h1>
            <span>共 <strong>${empty orders ? 0 : orders.size()}</strong> 个订单</span>
        </div>

        <!-- 简化提示显示逻辑，只保留一个提示 -->
        <c:if test="${not empty successMessage || param.paymentSuccess eq 'true'}">
            <div class="alert alert-success" id="successAlert">
                <i class="fas fa-check-circle"></i> 
                ${not empty successMessage ? successMessage : '支付成功！'}
                <button type="button" class="alert-close" onclick="closeAlert('successAlert')">&times;</button>
            </div>
            
            <script>
                // 自动隐藏提示消息
                setTimeout(function() {
                    const alertElement = document.getElementById('successAlert');
                    if (alertElement) {
                        alertElement.style.opacity = '0';
                        setTimeout(function() {
                            if (alertElement && alertElement.parentNode) {
                                alertElement.parentNode.removeChild(alertElement);
                            }
                        }, 300);
                    }
                }, 3000);
            </script>
        </c:if>

        <%-- 核心修复：移除c:choose内的所有注释和多余空行 --%>
        <c:choose>
            <c:when test="${not empty orders and orders.size() > 0}">
                <c:forEach var="order" items="${orders}">
                    <div class="order-card">
                        <div class="order-card-header">
                            <div>
                                <span class="order-number">订单号: ${order.orderNumber}</span>
                                <span class="order-date">
                                    <fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm:ss" />
                                </span>
                            </div>
                            <span class="status-badge status-${order.status}">
                                ${order.statusText}
                            </span>
                        </div>

                        <div class="order-card-body">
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
                                    <c:forEach var="item" items="${order.orderItems}">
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
                                <!-- 修正查看详情的链接，使用正确的action参数 -->
                                <a href="order?action=detail&id=${order.id}" class="btn btn-primary">
                                    <i class="fas fa-eye"></i> 查看详情
                                </a>

                                <%-- 嵌套c:choose也移除注释，保持纯净 --%>
                                <c:choose>
                                    <c:when test="${order.canCancel()}">
                                        <a href="order?action=cancel&id=${order.id}" 
                                           class="btn btn-danger" 
                                           onclick="return confirm('确定要取消订单【${order.orderNumber}】吗？')">
                                            <i class="fas fa-times"></i> 取消订单
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="btn btn-disabled">
                                            <i class="fas fa-times"></i> 取消订单
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </c:when>
            <c:otherwise>
                <div class="empty-orders">
                    <img src="images/shopping_cart.jpg" alt="暂无订单" onerror="this.src='images/shopping_cart.jpg'">
                    <h2>您还没有任何订单</h2>
                    <p>快去下单吧，超多好物等你选购~</p>
                    <a href="index.jsp" class="btn btn-primary" style="margin-top:20px;">
                        <i class="fas fa-shopping-bag"></i> 去购物
                    </a>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <script>
        // 页面加载时初始化
        document.addEventListener('DOMContentLoaded', function() {
            console.log('订单列表页面加载完成');
            
            // 更新订单状态徽章样式
            const statusBadges = document.querySelectorAll('.status-badge');
            statusBadges.forEach(badge => {
                const status = badge.dataset.status;
                badge.classList.add('status-' + status);
                
                // 添加调试信息
                console.log('订单状态:', status, '显示文本:', badge.textContent);
            });
            
            // 检查URL参数中是否有支付成功的标记
            const urlParams = new URLSearchParams(window.location.search);
            const success = urlParams.get('paymentSuccess');
            
            console.log('URL参数中的paymentSuccess值:', success);
            
            // 强制显示一个测试提示消息，以确认JavaScript是否正常工作
            if (window.location.href.indexOf('test_alert=1') > -1) {
                const testAlert = document.createElement('div');
                testAlert.className = 'alert alert-success';
                testAlert.innerHTML = '<i class="fas fa-check-circle"></i> 测试提示消息 - JavaScript正常工作';
                testAlert.id = 'testAlert';
                document.querySelector('.order-list-container').insertBefore(testAlert, document.querySelector('.order-list-container').firstChild);
                
                // 2秒后自动隐藏测试消息
                setTimeout(function() {
                    if (testAlert.parentNode) {
                        testAlert.parentNode.removeChild(testAlert);
                    }
                }, 2000);
            }
        });
        
        // 关闭提示消息的函数
        function closeAlert(alertId) {
            const alertElement = document.getElementById(alertId);
            if (alertElement) {
                alertElement.style.opacity = '0';
                setTimeout(function() {
                    if (alertElement && alertElement.parentNode) {
                        alertElement.parentNode.removeChild(alertElement);
                    }
                }, 300);
            }
        }
    </script>
</body>
</html>