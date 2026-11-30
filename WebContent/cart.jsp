<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    // 统一编码
    request.setCharacterEncoding("UTF-8");
    response.setContentType("text/html;charset=UTF-8");
    
    // 检查session中的用户信息
    System.out.println("cart.jsp: Session ID = " + session.getId());
    System.out.println("cart.jsp: User ID = " + session.getAttribute("userId"));
    System.out.println("cart.jsp: Username = " + session.getAttribute("username"));
    
    // 校验userId而非user，与CartServlet保持一致
    if (session.getAttribute("userId") == null) {
        System.out.println("cart.jsp: 用户未登录，重定向到登录页面");
        response.sendRedirect("login.jsp?redirect=cart"); 
        return;
    }
    
    //直接访问JSP时重定向到CartServlet获取数据
    if (request.getAttribute("cartItems") == null) {
        System.out.println("cart.jsp: 没有cartItems属性，重定向到CartServlet");
        response.sendRedirect("cart"); // 触发Servlet查询数据
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>我的购物车 - Shopping 生活选物</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/theme.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <!-- 顶部公告条 -->
    <div class="announce-bar">
        <div class="announce-inner">
            <span class="announce-item"><i class="fas fa-truck"></i> 满 ¥299 包邮</span>
            <span class="announce-dot"></span>
            <span class="announce-item"><i class="fas fa-rotate-left"></i> 7 天无理由退换</span>
            <span class="announce-dot"></span>
            <span class="announce-item"><i class="fas fa-shield-halved"></i> 官方授权 · 正品保障</span>
        </div>
    </div>

    <!-- 顶部导航栏 -->
    <nav class="navbar">
        <div class="nav-container">
            <div class="nav-brand">
                <a href="index.jsp">
                    <span class="brand-mark">S</span>
                    <span class="brand-name">Shopping</span>
                </a>
            </div>

            <div class="nav-main">
                <a href="index.jsp">首页</a>
                <a href="product?action=list">全部商品</a>
                <a href="product?action=list&amp;category=%E7%94%B5%E5%AD%90%E4%BA%A7%E5%93%81">电子产品</a>
                <a href="product?action=list&amp;category=%E5%AE%B6%E7%94%B5">家电</a>
                <a href="product?action=list&amp;category=%E6%9C%8D%E8%A3%85%E9%9E%8B%E5%B8%BD">服装鞋帽</a>
                <a href="product?action=list&amp;category=%E5%9B%BE%E4%B9%A6">图书</a>
            </div>

            <div class="nav-right">
                <div class="nav-search">
                    <form action="index.jsp" method="get">
                        <input type="text" name="keyword" placeholder="搜索商品..."
                               value="${searchKeyword != null ? searchKeyword : ''}">
                        <!-- 保留分类参数在搜索表单中 -->
                        <c:if test="${category != null}">
                            <input type="hidden" name="category" value="${category}">
                        </c:if>
                        <button type="submit" aria-label="搜索"><i class="fas fa-search"></i></button>
                    </form>
                </div>

                <div class="nav-account">
                    <% if (session.getAttribute("user") != null) { %>
                        <div class="user-dropdown">
                            <a href="javascript:;" class="user-link">
                                <i class="fas fa-user"></i> 个人中心 (<%= session.getAttribute("username") %>)
                                <i class="fas fa-chevron-down dropdown-icon"></i>
                            </a>
                            <div class="user-dropdown-menu">
                                <a href="user" class="dropdown-item">
                                    <i class="fas fa-user-circle"></i> 我的资料
                                </a>
                                <a href="order" class="dropdown-item">
                                    <i class="fas fa-file-invoice"></i> 我的订单
                                </a>
                                <a href="user?action=logout" class="dropdown-item">
                                    <i class="fas fa-sign-out-alt"></i> 退出登录
                                </a>
                            </div>
                        </div>
                    <% } else { %>
                        <a href="login.jsp">登录</a>
                        <span class="nav-sep">/</span>
                        <a href="register.jsp" class="nav-reg">注册</a>
                    <% } %>
                </div>

                <a href="cart" class="nav-cart">
                    <i class="fas fa-shopping-bag"></i>
                    <span>购物车</span>
                </a>
            </div>
        </div>
    </nav>

    <div class="cart-shell">
        <!-- 错误信息显示 -->
        <c:if test="${not empty param.error}">
            <div class="alert alert-error">
                <i class="fas fa-exclamation-circle"></i> ${param.error}
            </div>
        </c:if>
        
        <!-- 成功信息显示 -->
        <c:if test="${not empty param.success}">
            <div class="alert alert-success">
                <i class="fas fa-check-circle"></i> ${param.success}
            </div>
        </c:if>
        <input type="hidden" id="cartItemsSize" value="${cartItems != null ? cartItems.size() : 0}">
        
        <div class="cart-title-row">
            <div>
                <span class="eyebrow">Your Bag · 购物袋</span>
                <h1>我的购物车</h1>
            </div>
            <span class="cart-count">共 ${cartItems != null ? cartItems.size() : 0} 件商品</span>
        </div>

        <c:choose>
            <c:when test="${not empty cartItems && cartItems.size() > 0}">
                <div class="cart-layout">
                    <div class="cart-main">
                        <div class="cart-items">
                            <c:forEach var="item" items="${cartItems}" varStatus="status">
                                <article class="cart-item-card">
                                    <div class="cart-item-content">
                                        <div class="item-image">
                                            <c:choose>
                                                <c:when test="${not empty item.product}">
                                                    <img src="images/${not empty item.product.imageUrl ? item.product.imageUrl : 'shopping_cart.jpg'}" 
                                                         alt="${item.product.name}" 
                                                         onerror="this.src='images/shopping_cart.jpg'">
                                                </c:when>
                                                <c:otherwise>
                                                    <img src="images/shopping_cart.jpg" alt="默认图片">
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div class="item-info">
                                            <h3 class="item-name">
                                                <c:choose>
                                                    <c:when test="${not empty item.product}">
                                                        ${item.product.name}
                                                    </c:when>
                                                    <c:otherwise>
                                                        商品ID: ${item.productId} (商品已下架)
                                                    </c:otherwise>
                                                </c:choose>
                                            </h3>
                                            
                                            <p class="item-price">
                                                单价: 
                                                <c:choose>
                                                    <c:when test="${not empty item.product}">
                                                        ¥<fmt:formatNumber value="${item.product.priceDouble}" pattern="#,##0.00"/>
                                                    </c:when>
                                                    <c:otherwise>
                                                        (商品信息缺失)
                                                    </c:otherwise>
                                                </c:choose>
                                            </p>
                                            
                                            <div class="item-actions">
                                                <form action="cart" method="post" class="update-form" id="update-form-${item.id}">
                                                    <input type="hidden" name="action" value="update">
                                                    <input type="hidden" name="cartId" value="${item.id}">
                                                    <div class="quantity-control">
                                                        <button type="button" class="quantity-btn" onclick="changeQuantity(${item.id}, -1)">-</button>
                                                        <input type="number" class="quantity-input" name="quantity" value="${item.quantity}" min="1" 
                                                               <c:if test="${not empty item.product}">max="${item.product.stock}"</c:if> 
                                                               id="qty-${item.id}">
                                                        <button type="button" class="quantity-btn" onclick="changeQuantity(${item.id}, 1)">+</button>
                                                    </div>
                                                </form>
                                                
                                                <form action="cart" method="post" style="display: inline;">
                                                    <input type="hidden" name="action" value="remove">
                                                    <input type="hidden" name="cartId" value="${item.id}">
                                                    <button type="submit" class="remove-btn" title="删除" onclick="return confirm('确定要删除这个商品吗？')">
                                                        <i class="fas fa-trash-alt"></i> 删除
                                                    </button>
                                                </form>
                                            </div>
                                        </div>
                                        <div class="item-total">
                                            <small>小计</small>
                                            <c:choose>
                                                <c:when test="${not empty item.product}">
                                                    ¥<fmt:formatNumber value="${item.totalPrice}" pattern="#,##0.00"/>
                                                </c:when>
                                                <c:otherwise>
                                                    (计算失败)
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </article>
                            </c:forEach>
                        </div>
                    </div>

                    <aside class="cart-aside">
                        <div class="summary-card">
                            <h2>订单摘要</h2>
                            <div class="summary-kicker">Order Summary</div>

                            <div class="summary-row">
                                <span>商品总价</span>
                                <span>¥<fmt:formatNumber value="${total}" pattern="#,##0.00"/></span>
                            </div>
                            <div class="summary-row">
                                <span>运费</span>
                                <span>¥0.00</span>
                            </div>
                            <div class="summary-total">
                                <span>应付总额</span>
                                <span>¥<fmt:formatNumber value="${total}" pattern="#,##0.00"/></span>
                            </div>

                            <!--提交订单的表单（包含收货地址输入） -->
                            <form action="order" method="get" id="orderForm">
                                <input type="hidden" name="action" value="confirm">
                                <div class="address-field">
                                    <label for="address">收货地址</label>
                                    <input type="text" name="address" id="address" required
                                           value="${not empty currentUser.address ? currentUser.address : ''}"
                                           placeholder="请输入详细收货地址">
                                </div>
                                <button type="submit" class="checkout-btn" 
                                        onclick="return confirm('确认提交订单吗？提交后购物车将清空~')">
                                    <i class="fas fa-credit-card"></i> 提交订单
                                </button>
                            </form>

                            <p class="summary-note">满 ¥299 包邮 · 7 天无理由退换 · 官方授权正品</p>
                        </div>
                    </aside>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-cart">
                    <img src="images/shopping_cart.jpg" alt="空购物车">
                    <h2>您的购物车空空如也</h2>
                    <p>快去挑选心仪的商品吧</p>
                    <p style="color:#72776D; font-size:12.5px; margin-top:10px;">
                        <c:if test="${empty cartItems}">
                            (购物车数据为空，可能是未添加商品或数据库查询异常)
                        </c:if>
                    </p>
                    <button onclick="window.location.href='index.jsp'" class="btn-add-to-cart empty-btn">
                        <i class="fas fa-shopping-bag"></i> 去逛逛
                    </button>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- 页脚 -->
    <footer class="footer">
        <div class="footer-content">
            <div class="footer-grid">
                <div class="footer-brand">
                    <div class="nav-brand">
                        <a href="index.jsp">
                            <span class="brand-mark">S</span>
                            <span class="brand-name">Shopping</span>
                        </a>
                    </div>
                    <p>生活选物商城。从家居、日用、数码、服饰到图书，挑选耐看、耐用、值得长期相处的物件。</p>
                </div>
                <div class="footer-col">
                    <h4>购物</h4>
                    <a href="index.jsp">首页</a>
                    <a href="product?action=list">全部商品</a>
                    <a href="cart">购物车</a>
                    <a href="order">我的订单</a>
                </div>
                <div class="footer-col">
                    <h4>服务</h4>
                    <a href="#">关于我们</a>
                    <a href="#">联系我们</a>
                    <a href="#">隐私政策</a>
                    <a href="#">服务条款</a>
                </div>
                <div class="footer-col">
                    <h4>客服时间</h4>
                    <p style="color:#A8AC9D; font-size:12.5px; line-height:1.9; margin:0;">
                        周一至周日 9:00 - 21:00<br>
                        满 ¥299 包邮 · 7 天无理由退换
                    </p>
                </div>
            </div>
            <div class="footer-bottom">
                <span>&copy; 2025 Shopping. All rights reserved.</span>
                <span class="mono">Made for everyday life</span>
            </div>
        </div>
    </footer>

    <script src="js/theme.js"></script>
    <script>
        // 数量修改逻辑
        function changeQuantity(cartId, change) {
            var quantityInput = document.getElementById('qty-' + cartId);
            var form = document.getElementById('update-form-' + cartId);
            if (!quantityInput || !form) return; // 防御性判断
            
            var current = parseInt(quantityInput.value) || 1;
            var max = parseInt(quantityInput.max) || 999;
            var min = parseInt(quantityInput.min) || 1;
            
            var newValue = current + change;
            if (newValue >= min && newValue <= max) {
                quantityInput.value = newValue;
                form.submit();
            }
        }
    </script>
</body>
</html>
