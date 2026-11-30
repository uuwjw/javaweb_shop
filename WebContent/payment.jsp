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
        String redirectUrl = "order?action=payment&id=" + request.getParameter("id");
        response.sendRedirect("login.jsp?redirect=" + java.net.URLEncoder.encode(redirectUrl, "UTF-8"));
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>订单支付 - ShopOnline</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/theme.css">
    <!-- 优化字体加载，避免因网络慢导致页面渲染延迟 -->
    <link rel="preconnect" href="https://cdnjs.cloudflare.com">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" 
          integrity="sha512-9usAa10IRO0HhonpyAIVpjrylPvoDwiPUiKdWk5t3PyolY1cOd4DSE0Ga+ri4AuTroPR5aQvXU9xC6qOPnzFeg==" 
          crossorigin="anonymous" referrerpolicy="no-referrer" />
    <style>
        /* 全局容器 */
        .payment-container {
            max-width: 800px;
            margin: 20px auto;
            padding: 0 20px;
        }
        
        /* 页面头部 */
        .payment-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #eee;
            padding-bottom: 10px;
            margin-bottom: 20px;
        }
        
        /* 支付卡片 */
        .payment-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            margin-bottom: 20px;
            overflow: hidden;
        }
        
        /* 卡片头部 */
        .payment-card-header {
            padding: 15px 20px;
            background: #f8f9fa;
            border-bottom: 1px solid #eee;
        }
        
        /* 支付内容区域 */
        .payment-card-body {
            padding: 20px;
        }
        
        /* 订单信息 */
        .order-info {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
            padding: 15px;
            background: #f8f9fa;
            border-radius: 4px;
        }
        
        .info-group {
            margin-bottom: 10px;
        }
        
        .info-group label {
            display: block;
            font-weight: bold;
            margin-bottom: 5px;
            color: #333;
        }
        
        .info-group span {
            display: block;
            color: #666;
        }
        
        /* 支付方式选择 */
        .payment-methods {
            margin: 20px 0;
        }
        
        .method-title {
            font-weight: bold;
            margin-bottom: 10px;
            color: #333;
        }
        
        .method-options {
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
        }
        
        .method-option {
            border: 1px solid #ddd;
            border-radius: 4px;
            padding: 10px 15px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .method-option:hover {
            border-color: #1890ff;
            background: #e6f7ff;
        }
        
        .method-option.selected {
            border-color: #1890ff;
            background: #e6f7ff;
            position: relative;
        }
        
        .method-option.selected::after {
            content: "✓";
            position: absolute;
            top: -8px;
            right: -8px;
            background: #1890ff;
            color: white;
            width: 20px;
            height: 20px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
        }
        
        /* 商品列表 */
        .payment-items {
            width: 100%;
            border-collapse: collapse;
            margin: 20px 0;
        }
        
        .payment-items th {
            background: #f8f9fa;
            padding: 10px;
            text-align: left;
            font-weight: bold;
            font-size: 14px;
        }
        
        .payment-items td {
            padding: 10px;
            border-bottom: 1px solid #eee;
            font-size: 14px;
        }
        
        .item-image {
            width: 50px;
            height: 50px;
        }
        
        .item-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 4px;
        }
        
        /* 支付汇总 */
        .payment-summary {
            text-align: right;
            font-size: 18px;
            font-weight: bold;
            color: #ff6b6b;
            margin: 20px 0;
            padding: 15px;
            background: #fff7f7;
            border-radius: 4px;
        }
        
        /* 支付按钮 */
        .payment-btn {
            display: block;
            width: 100%;
            padding: 12px;
            background: #52c41a;
            color: white;
            border: none;
            border-radius: 4px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            text-align: center;
            margin: 20px 0;
        }
        
        .payment-btn:hover {
            background: #3fab17;
        }
        
        .payment-btn:disabled {
            background: #ccc;
            cursor: not-allowed;
        }
        
        /* 返回按钮 */
        .btn-secondary {
            padding: 8px 16px;
            background: #f5f5f5;
            color: #666;
            border: none;
            border-radius: 4px;
            text-decoration: none;
            display: inline-block;
        }
        
        .btn-secondary:hover {
            background: #e0e0e0;
        }
        
        /* 响应式适配 */
        @media (max-width: 768px) {
            .order-info {
                grid-template-columns: 1fr;
            }
            
            .method-options {
                flex-direction: column;
            }
        }
        
        /* 成功/错误提示 */
        .alert {
            padding: 12px 16px;
            margin-bottom: 20px;
            border-radius: 4px;
            display: flex;
            align-items: center;
            gap: 8px;
            position: relative;
        }
        
        .alert-success {
            background-color: #f6ffed;
            border: 1px solid #b7eb8f;
            color: #52c41a;
        }
        
        .alert-error {
            background-color: #fff2f0;
            border: 1px solid #ffccc7;
            color: #ff4d4f;
        }
        
        /* 提示框关闭按钮 */
        .alert-close {
            position: absolute;
            top: 8px;
            right: 8px;
            font-size: 20px;
            font-weight: bold;
            line-height: 1;
            color: currentColor;
            opacity: 0.7;
            background: transparent;
            border: none;
            cursor: pointer;
            padding: 0;
            width: 20px;
            height: 20px;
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

    <div class="payment-container">
        <div class="payment-header">
            <h1><i class="fas fa-credit-card"></i> 订单支付</h1>
            <a href="order?action=detail&id=<%= request.getParameter("id") %>" class="btn-secondary">
                <i class="fas fa-arrow-left"></i> 返回订单详情
            </a>
        </div>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-error">
                <i class="fas fa-exclamation-circle"></i> ${errorMessage}
            </div>
        </c:if>
        
        <c:if test="${not empty successMessage}">
            <div class="alert alert-success" id="successAlert">
                <i class="fas fa-check-circle"></i> ${successMessage}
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

        <c:if test="${not empty order}">
            <div class="payment-card">
                <div class="payment-card-header">
                    <h2>订单信息</h2>
                </div>
                
                <div class="payment-card-body">
                    <div class="order-info">
                        <div class="info-group">
                            <label>订单号</label>
                            <span>${order.orderNumber}</span>
                        </div>
                        
                        <div class="info-group">
                            <label>下单时间</label>
                            <span>
                                <fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm:ss" />
                            </span>
                        </div>
                        
                        <div class="info-group">
                            <label>收货人</label>
                            <span>${user.username}</span>
                        </div>
                        
                        <div class="info-group">
                            <label>收货地址</label>
                            <span>${order.shippingAddress}</span>
                        </div>
                    </div>
                    
                    <div class="payment-methods">
                        <div class="method-title">选择支付方式</div>
                        <div class="method-options">
                            <div class="method-option selected" data-method="alipay">
                                <i class="fab fa-alipay"></i> 支付宝
                            </div>
                            <div class="method-option" data-method="wechat">
                                <i class="fab fa-weixin"></i> 微信支付
                            </div>
                            <div class="method-option" data-method="unionpay">
                                <i class="fas fa-credit-card"></i> 银联支付
                            </div>
                        </div>
                    </div>
                    
                    <table class="payment-items">
                        <thead>
                            <tr>
                                <th width="60">商品图片</th>
                                <th>商品名称</th>
                                <th width="80">单价</th>
                                <th width="60">数量</th>
                                <th width="80">小计</th>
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
                    
                    <div class="payment-summary">
                        应付金额: ¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/>
                    </div>
                    
                    <form action="order?action=processPayment" method="post">
                        <input type="hidden" name="id" value="${order.id}">
                        <input type="hidden" name="paymentMethod" id="paymentMethod" value="alipay">
                        
                        <button type="submit" class="payment-btn">
                            <i class="fas fa-credit-card"></i> 确认支付 ¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/>
                        </button>
                    </form>
                </div>
            </div>
        </c:if>
    </div>

    <script>
        // 页面加载时初始化
        document.addEventListener('DOMContentLoaded', function() {
            console.log('支付页面加载完成');
            
            // 检测网络状态
            function checkNetworkStatus() {
                const onlineStatus = navigator.onLine;
                console.log('网络状态:', onlineStatus ? '在线' : '离线');
                
                if (!onlineStatus) {
                    // 显示网络状态提示
                    const offlineAlert = document.createElement('div');
                    offlineAlert.className = 'alert alert-error';
                    offlineAlert.innerHTML = '<i class="fas fa-exclamation-circle"></i> 检测到网络连接不稳定，请检查网络连接后再试';
                    offlineAlert.id = 'networkAlert';
                    if (document.querySelector('.payment-container')) {
                        document.querySelector('.payment-container').insertBefore(offlineAlert, document.querySelector('.payment-container').firstChild);
                    }
                }
            }
            
            // 检查初始网络状态
            checkNetworkStatus();
            
            // 监听网络状态变化
            window.addEventListener('online', checkNetworkStatus);
            window.addEventListener('offline', checkNetworkStatus);
            
            // 支付方式选择
            const methodOptions = document.querySelectorAll('.method-option');
            const paymentMethodInput = document.getElementById('paymentMethod');
            
            if (methodOptions.length > 0 && paymentMethodInput) {
                methodOptions.forEach(option => {
                    option.addEventListener('click', function() {
                        // 移除所有选项的选中状态
                        methodOptions.forEach(opt => opt.classList.remove('selected'));
                        
                        // 添加当前选项的选中状态
                        this.classList.add('selected');
                        
                        // 更新隐藏输入框的值
                        paymentMethodInput.value = this.dataset.method;
                        console.log('选择支付方式:', this.dataset.method);
                    });
                });
            } else {
                console.warn('未找到支付方式选项或输入框');
            }
            
            // 强制显示一个测试提示消息，以确认JavaScript是否正常工作
            if (window.location.href.indexOf('test_alert=1') > -1) {
                const testAlert = document.createElement('div');
                testAlert.className = 'alert alert-success';
                testAlert.innerHTML = '<i class="fas fa-check-circle"></i> 测试提示消息 - JavaScript正常工作';
                testAlert.id = 'testAlert';
                if (document.querySelector('.payment-container')) {
                    document.querySelector('.payment-container').insertBefore(testAlert, document.querySelector('.payment-container').firstChild);
                }
                
                // 2秒后自动隐藏测试消息
                setTimeout(function() {
                    if (testAlert.parentNode) {
                        testAlert.parentNode.removeChild(testAlert);
                    }
                }, 2000);
            }
            
            // 添加支付按钮加载状态
            const paymentForm = document.querySelector('form[action="order?action=processPayment"]');
            if (paymentForm) {
                const submitButton = paymentForm.querySelector('.payment-btn');
                if (submitButton) {
                    paymentForm.addEventListener('submit', function(e) {
                        // 阻止表单默认提交，以便我们可以处理
                        e.preventDefault();
                        
                        // 验证表单数据
                        const orderIdInput = paymentForm.querySelector('input[name="id"]');
                        const paymentMethodInput = paymentForm.querySelector('input[name="paymentMethod"]');
                        
                        if (!orderIdInput || !orderIdInput.value) {
                            alert('订单ID缺失，请刷新页面后重试');
                            return;
                        }
                        
                        if (!paymentMethodInput || !paymentMethodInput.value) {
                            alert('请选择支付方式');
                            return;
                        }
                        
                        console.log('表单验证通过，订单ID:', orderIdInput.value, '支付方式:', paymentMethodInput.value);
                        
                        // 禁用提交按钮并显示加载状态
                        submitButton.disabled = true;
                        submitButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> 处理中...';
                        
                        // 记录表单提交事件
                        console.log('表单提交开始');
                        
                        // 使用原生表单提交
                        paymentForm.submit();
                        
                        // 设置5秒超时，防止按钮一直禁用
                        setTimeout(function() {
                            submitButton.disabled = false;
                            submitButton.innerHTML = '<i class="fas fa-credit-card"></i> 确认支付 ¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/>';
                        }, 5000);
                    });
                } else {
                    console.warn('未找到支付按钮');
                }
            } else {
                console.warn('未找到支付表单');
            }
            
            // 添加全局错误处理
            window.addEventListener('error', function(e) {
                console.error('页面发生错误:', e.error);
            });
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