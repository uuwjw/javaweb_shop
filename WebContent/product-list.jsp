<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.net.URLEncoder" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    // 强制设置请求编码，解决中文乱码
    request.setCharacterEncoding("UTF-8");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>商品列表 - Shopping 生活选物</title>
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
                    <!-- 搜索表单复用商品列表逻辑 -->
                    <form action="product" method="get">
                        <input type="hidden" name="action" value="list">
                        <input type="text" name="keyword" placeholder="搜索商品..."
                               value="${searchKeyword != null ? searchKeyword : ''}">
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

    <div class="page-shell">
        <div class="page-head">
            <div>
                <span class="eyebrow">Collection · 全部商品</span>
                <h1>
                    <c:choose>
                        <c:when test="${not empty category}">${category}</c:when>
                        <c:when test="${not empty searchKeyword}">搜索结果</c:when>
                        <c:otherwise>全部商品</c:otherwise>
                    </c:choose>
                </h1>
                <p class="page-head-sub">
                    <c:choose>
                        <c:when test="${not empty searchKeyword}">
                            正在为你查找与“${searchKeyword}”相关的商品，也可以继续切换分类。
                        </c:when>
                        <c:when test="${not empty category}">
                            这一类里，都是编辑实际体验过、愿意推荐给朋友的日常物件。
                        </c:when>
                        <c:otherwise>
                            按场景浏览，或使用分类筛选，找到适合长期相处的物件。
                        </c:otherwise>
                    </c:choose>
                </p>
            </div>
            <div class="page-count"><strong>${products != null ? products.size() : 0}</strong> 件商品</div>
        </div>

        <!-- 分类胶囊 + 保留原有 select 筛选逻辑 -->
        <c:url var="allUrl" value="/product">
            <c:param name="action" value="list"/>
            <c:if test="${not empty searchKeyword}">
                <c:param name="keyword" value="${searchKeyword}"/>
            </c:if>
        </c:url>
        <c:url var="electronicsUrl" value="/product">
            <c:param name="action" value="list"/>
            <c:param name="category" value="电子产品"/>
            <c:if test="${not empty searchKeyword}">
                <c:param name="keyword" value="${searchKeyword}"/>
            </c:if>
        </c:url>
        <c:url var="applianceUrl" value="/product">
            <c:param name="action" value="list"/>
            <c:param name="category" value="家电"/>
            <c:if test="${not empty searchKeyword}">
                <c:param name="keyword" value="${searchKeyword}"/>
            </c:if>
        </c:url>
        <c:url var="wearUrl" value="/product">
            <c:param name="action" value="list"/>
            <c:param name="category" value="服装鞋帽"/>
            <c:if test="${not empty searchKeyword}">
                <c:param name="keyword" value="${searchKeyword}"/>
            </c:if>
        </c:url>
        <c:url var="bookUrl" value="/product">
            <c:param name="action" value="list"/>
            <c:param name="category" value="图书"/>
            <c:if test="${not empty searchKeyword}">
                <c:param name="keyword" value="${searchKeyword}"/>
            </c:if>
        </c:url>

        <div class="filter-bar">
            <div class="pill-group">
                <a href="${allUrl}" class="pill ${empty category ? 'active' : ''}">全部商品</a>
                <a href="${electronicsUrl}" class="pill ${category == '电子产品' ? 'active' : ''}">电子产品</a>
                <a href="${applianceUrl}" class="pill ${category == '家电' ? 'active' : ''}">家电</a>
                <a href="${wearUrl}" class="pill ${category == '服装鞋帽' ? 'active' : ''}">服装鞋帽</a>
                <a href="${bookUrl}" class="pill ${category == '图书' ? 'active' : ''}">图书</a>
            </div>

            <form action="product" method="get" class="filter-form">
                <input type="hidden" name="action" value="list">
                <c:if test="${not empty searchKeyword}">
                    <input type="hidden" name="keyword" value="${searchKeyword}">
                </c:if>
                <label for="categorySelect">分类</label>
                <select name="category" id="categorySelect">
                    <option value="">所有分类</option>
                    <option value="电子产品" ${category == '电子产品' ? 'selected' : ''}>电子产品</option>
                    <option value="家电" ${category == '家电' ? 'selected' : ''}>家电</option>
                    <option value="服装鞋帽" ${category == '服装鞋帽' ? 'selected' : ''}>服装鞋帽</option>
                    <option value="图书" ${category == '图书' ? 'selected' : ''}>图书</option>
                </select>
                <button type="submit" class="apply-filters">应用筛选</button>
            </form>
        </div>

        <c:if test="${not empty searchKeyword}">
            <div style="margin-bottom:18px;">
                <span class="search-note"><i class="fas fa-magnifying-glass"></i> 搜索关键词：${searchKeyword}</span>
            </div>
        </c:if>

        <div class="product-grid">
            <c:if test="${not empty products}">
                <c:forEach var="product" items="${products}">
                    <article class="product-card">
                        <a href="product?action=detail&id=${product.id}" class="product-image" aria-label="${product.name}">
                            <img src="images/${product.safeImageUrl}" alt="${product.name}">
                        </a>
                        <div class="product-info">
                            <span class="product-cat">${not empty product.category ? product.category : '生活选物'}</span>
                            <h3 class="product-name">${product.name}</h3>
                            <p class="product-desc">${product.description}</p>
                            <div class="product-price">¥<fmt:formatNumber value="${product.priceDouble}" pattern="#,##0.00"/></div>
                            <div class="product-actions">
                                <a href="product?action=detail&id=${product.id}" class="btn-detail">查看详情</a>
                                <form action="cart" method="post" class="add-to-cart-form" style="display: inline; flex: 1;">
                                    <input type="hidden" name="action" value="add">
                                    <input type="hidden" name="productId" value="${product.id}">
                                    <input type="hidden" name="quantity" value="1">
                                    <button type="submit" class="btn-add-cart" onclick="return checkLogin()" style="width: 100%;">
                                        <i class="fas fa-cart-plus"></i> 加入购物车
                                    </button>
                                </form>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </c:if>

            <c:if test="${empty products}">
                <div class="no-products">
                    <p>没有找到相关商品</p>
                    <a href="product?action=list">查看所有商品</a>
                </div>
            </c:if>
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
        // 登录校验逻辑
        function checkLogin() {
            <% if (session.getAttribute("user") == null) { %>
                if (confirm('您需要登录才能添加商品到购物车，是否现在登录？')) {
                    window.location.href = 'login.jsp?redirect=' + encodeURIComponent(window.location.href);
                }
                return false;
            <% } %>
            return true;
        }
    </script>
</body>
</html>
