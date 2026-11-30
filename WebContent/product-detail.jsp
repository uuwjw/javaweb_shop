<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    // 如果直接访问此页面且没有product属性，重定向到首页
    if (request.getAttribute("product") == null) {
        String productId = request.getParameter("id");
        if (productId != null && !productId.trim().isEmpty()) {
            response.sendRedirect("product?action=detail&id=" + productId);
        } else {
            response.sendRedirect("index.jsp");
        }
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${product.name} - Shopping 生活选物</title>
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
                <a href="product?action=list" class="active">全部商品</a>
                <a href="product?action=list&amp;category=%E7%94%B5%E5%AD%90%E4%BA%A7%E5%93%81">电子产品</a>
                <a href="product?action=list&amp;category=%E5%AE%B6%E7%94%B5">家电</a>
                <a href="product?action=list&amp;category=%E6%9C%8D%E8%A3%85%E9%9E%8B%E5%B8%BD">服装鞋帽</a>
                <a href="product?action=list&amp;category=%E5%9B%BE%E4%B9%A6">图书</a>
            </div>

            <div class="nav-right">
                <div class="nav-search">
                    <form action="product" method="get">
                        <input type="hidden" name="action" value="search">
                        <input type="text" name="keyword" placeholder="搜索商品...">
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

    <div class="detail-wrap">
        <c:url var="categoryUrl" value="/product">
            <c:param name="action" value="list"/>
            <c:param name="category" value="${product.category}"/>
        </c:url>

        <!-- 面包屑 -->
        <div class="breadcrumb">
            <a href="index.jsp">首页</a>
            <span>/</span>
            <a href="${categoryUrl}">${product.category}</a>
            <span>/</span>
            <span class="current">${product.name}</span>
        </div>

        <div class="detail-layout">
            <div class="detail-media">
                <div class="main-image">
                    <img src="images/${product.safeImageUrl}" alt="${product.name}" id="mainImage">
                </div>
                <span class="detail-media-note">Product Photo · 商品实拍</span>
            </div>

            <div class="detail-info">
                <span class="detail-eyebrow">${product.category} · No.${product.id}</span>
                <h1 class="detail-title">${product.name}</h1>

                <div class="detail-price-row">
                    <span class="detail-price">¥<fmt:formatNumber value="${product.priceDouble}" pattern="#,##0.00"/></span>
                    <span class="detail-price-note">含税价 · 满 ¥299 包邮</span>
                    <span class="stock-pill ${product.stock > 0 ? 'in-stock' : 'out-stock'}">
                        ${product.stockStatus}
                    </span>
                </div>

                <div class="detail-block">
                    <h3>商品描述</h3>
                    <p class="detail-desc">${product.description}</p>
                </div>

                <div class="detail-block">
                    <h3>商品规格</h3>
                    <table class="spec-list">
                        <tr>
                            <td>商品编号</td>
                            <td>${product.id}</td>
                        </tr>
                        <tr>
                            <td>商品分类</td>
                            <td>${product.category}</td>
                        </tr>
                        <tr>
                            <td>库存数量</td>
                            <td>${product.stock} 件</td>
                        </tr>
                    </table>
                </div>

                <div class="service-list">
                    <span class="service-item"><i class="fas fa-truck-fast"></i> 满 ¥299 包邮</span>
                    <span class="service-item"><i class="fas fa-rotate-left"></i> 7 天无理由退换</span>
                    <span class="service-item"><i class="fas fa-shield-halved"></i> 官方授权正品</span>
                </div>

                <c:choose>
                    <c:when test="${product.stock > 0}">
                        <div class="buy-row">
                            <div class="qty-selector">
                                <button type="button" onclick="changeQuantity(-1)" aria-label="减少数量">-</button>
                                <input type="number" id="quantity" value="1" min="1" max="${product.stock}" aria-label="购买数量">
                                <button type="button" onclick="changeQuantity(1)" aria-label="增加数量">+</button>
                            </div>

                            <form action="cart" method="post" style="display: flex; flex: 1 1 150px; min-width: 140px;">
                                <input type="hidden" name="action" value="add">
                                <input type="hidden" name="productId" value="${product.id}">
                                <input type="hidden" name="quantity" value="1" id="hiddenQuantity">
                                <button type="submit" class="btn-add-to-cart" onclick="return addToCart()" style="width: 100%;">
                                    <i class="fas fa-shopping-cart"></i> 加入购物车
                                </button>
                            </form>

                            <button type="button" class="btn-buy-now" onclick="buyNow()">
                                <i class="fas fa-bolt"></i> 立即购买
                            </button>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="out-of-stock">
                            <p class="out-of-stock-msg">该商品暂时缺货</p>
                            <p>留下邮箱，到货时我们会第一时间通知你。</p>
                            <button type="button" class="btn-notify" onclick="notifyWhenAvailable()">到货通知</button>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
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
        function changeQuantity(change) {
            var quantityInput = document.getElementById('quantity');
            var hiddenQuantity = document.getElementById('hiddenQuantity');
            var current = parseInt(quantityInput.value);
            var max = parseInt(quantityInput.max);
            var min = parseInt(quantityInput.min);
            
            var newValue = current + change;
            if (newValue >= min && newValue <= max) {
                quantityInput.value = newValue;
                if (hiddenQuantity) {
                    hiddenQuantity.value = newValue;
                }
            }
        }
        
        function buyNow() {
            <% if (session.getAttribute("user") == null) { %>
                if (confirm('您需要登录才能购买商品，是否现在登录？')) {
                    window.location.href = 'login.jsp?redirect=' + encodeURIComponent(window.location.href);
                }
                return;
            <% } %>
            
            var productId = ${product.id};
            var quantity = document.getElementById('quantity').value;
            // 修改立即购买的跳转URL，使用OrderServlet的confirm动作
            window.location.href = 'order?action=confirm&productId=' + productId + '&quantity=' + quantity;
        }
        
        function notifyWhenAvailable() {
            var email = prompt('请输入您的邮箱，到货时我们会通知您：');
            if (email) {
                alert('设置成功！到货时我们会通过邮件通知您。');
            }
        }
        
        // 更新表单中的数量值
        var quantityField = document.getElementById('quantity');
        if (quantityField) {
            quantityField.addEventListener('change', function() {
                var hiddenQuantity = document.getElementById('hiddenQuantity');
                if (hiddenQuantity) {
                    hiddenQuantity.value = this.value;
                }
            });
        }
        
        // 检查登录状态并添加到购物车
        function addToCart() {
            <% if (session.getAttribute("user") == null) { %>
                // 用户未登录
                if (confirm('您需要登录才能添加商品到购物车，是否现在登录？')) {
                    window.location.href = 'login.jsp?redirect=' + encodeURIComponent(window.location.href);
                }
                return false;
            <% } %>
            
            // 用户已登录，更新数量值
            var quantity = document.getElementById('quantity').value;
            var hiddenInput = document.getElementById('hiddenQuantity');
            if (hiddenInput) {
                hiddenInput.value = quantity;
            }
            
            // 加入购物车成功提示由 theme.js 在购物车页面展示，避免系统 alert
            return true;
        }
    </script>
</body>
</html>
