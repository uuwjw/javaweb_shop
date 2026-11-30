<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.shopping.dao.ProductDAO" %>
<%@ page import="com.shopping.model.Product" %>
<%@ page import="java.util.List" %>
<%@ page import="java.net.URLEncoder" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    // 获取ProductDAO实例
    ProductDAO productDAO = new ProductDAO();
    
    // 初始化商品列表为所有商品
    List<Product> products = productDAO.getAllProducts();
    
    // 处理请求参数
    String searchKeyword = request.getParameter("keyword");
    String category = request.getParameter("category");
    String encodedKeyword = ""; // 用于URL编码的搜索关键词
    
    // 处理参数空值和空格
    if (searchKeyword != null) {
        searchKeyword = searchKeyword.trim();
        if (!searchKeyword.isEmpty()) {
            encodedKeyword = URLEncoder.encode(searchKeyword, "UTF-8");
        } else {
            searchKeyword = null;
        }
    }
    if (category != null) {
        category = category.trim();
        if (category.isEmpty()) {
            category = null;
        }
    }

    // 组合筛选逻辑：支持 仅搜索 / 仅分类 / 搜索+分类（修正参数顺序）
    if (searchKeyword != null && category != null) {
        products = productDAO.searchProductsByCategory(category, searchKeyword);
    } else if (searchKeyword != null) {
        products = productDAO.searchProducts(searchKeyword);
    } else if (category != null) {
        products = productDAO.getProductsByCategory(category);
    }
    
    // 将参数和商品列表存入request作用域
    request.setAttribute("searchKeyword", searchKeyword);
    request.setAttribute("category", category);
    request.setAttribute("products", products);
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Shopping 生活选物 · 把日常过成喜欢的样子</title>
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
                <a href="index.jsp" class="active">首页</a>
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

    <main>
        <!-- 首屏 -->
        <section class="hero">
            <div class="hero-copy">
                <span class="eyebrow">Life &amp; Objects · 生活选物</span>
                <h1 class="hero-title">把日常，过成<em>喜欢</em>的样子。</h1>
                <p class="hero-desc">
                    我们从家居、日用、数码、服饰与图书里，挑出那些耐看、耐用、值得长期相处的物件。
                    不追逐喧闹的促销，只把真正好用的东西，安静地放到你面前。
                </p>
                <div class="hero-actions">
                    <a href="product?action=list" class="btn-primary">
                        逛逛全部商品 <i class="fas fa-arrow-right"></i>
                    </a>
                    <a href="#editor-picks" class="btn-ghost">本周编辑推荐</a>
                </div>
                <div class="hero-stats">
                    <div class="hero-stat">
                        <strong>128<span style="font-size:15px;">+</span></strong>
                        <span>精选生活单品</span>
                    </div>
                    <div class="hero-stat">
                        <strong>24h</strong>
                        <span>下单后快速发货</span>
                    </div>
                    <div class="hero-stat">
                        <strong>4.9</strong>
                        <span>买手与用户评分</span>
                    </div>
                </div>
            </div>

            <div class="hero-visual">
                <span class="hero-tag top">编辑精选</span>
                <span class="hero-tag bottom">NEW ARRIVAL</span>
                <div class="hero-photo">
                    <img src="images/iphone.jpg" alt="编辑精选商品"
                         onerror="this.src='images/default-carousel.png'; this.alt='默认商品图';">
                </div>
            </div>
        </section>

        <!-- 信息条 -->
        <div class="ticker">
            <div class="ticker-inner">
                <span class="ticker-item"><i class="fas fa-sparkles"></i> 新品上架</span>
                <span class="ticker-sep"></span>
                <span class="ticker-item"><i class="fas fa-tags"></i> 精选品牌</span>
                <span class="ticker-sep"></span>
                <span class="ticker-item"><i class="fas fa-pen-nib"></i> 本周编辑推荐</span>
                <span class="ticker-sep"></span>
                <span class="ticker-item"><i class="fas fa-box-open"></i> 每周四上新</span>
                <span class="ticker-sep"></span>
                <span class="ticker-item"><i class="fas fa-location-dot"></i> 全场满 ¥299 包邮</span>
            </div>
        </div>

        <!-- 分类栏目 -->
        <section class="container section" id="collections">
            <div class="section-head">
                <div class="section-head-copy">
                    <span class="eyebrow">Collections · 04 个日常场景</span>
                    <h2 class="section-title">从生活的四个角落开始</h2>
                    <p class="section-desc">按场景挑选，比按销量挑选更容易找到真正适合自己的东西。</p>
                </div>
                <a href="product?action=list" class="section-link">查看全部 <i class="fas fa-arrow-right"></i></a>
            </div>

            <div class="category-grid">
                <a href="product?action=list&amp;category=%E5%AE%B6%E7%94%B5" class="category-card">
                    <span class="category-num">01</span>
                    <h3>居家生活</h3>
                    <p>小家电与日常器物，让家更安静、更顺手。</p>
                    <span class="category-arrow">HOME <i class="fas fa-arrow-right"></i></span>
                </a>
                <a href="product?action=list&amp;category=%E7%94%B5%E5%AD%90%E4%BA%A7%E5%93%81" class="category-card">
                    <span class="category-num">02</span>
                    <h3>数码装备</h3>
                    <p>手机、电脑与配件，性能与手感都要刚刚好。</p>
                    <span class="category-arrow">DIGITAL <i class="fas fa-arrow-right"></i></span>
                </a>
                <a href="product?action=list&amp;category=%E6%9C%8D%E8%A3%85%E9%9E%8B%E5%B8%BD" class="category-card">
                    <span class="category-num">03</span>
                    <h3>服装鞋帽</h3>
                    <p>舒服的材质与克制的设计，适合每天穿。</p>
                    <span class="category-arrow">WEAR <i class="fas fa-arrow-right"></i></span>
                </a>
                <a href="product?action=list&amp;category=%E5%9B%BE%E4%B9%A6" class="category-card">
                    <span class="category-num">04</span>
                    <h3>图书阅读</h3>
                    <p>留一点时间给纸页，也留一点时间给自己。</p>
                    <span class="category-arrow">READ <i class="fas fa-arrow-right"></i></span>
                </a>
            </div>
        </section>

        <!-- 商品区 -->
        <section class="container section" id="editor-picks">
            <div class="section-head">
                <div class="section-head-copy">
                    <span class="eyebrow">Editor's Picks · 本周编辑推荐</span>
                    <h2 class="section-title">最近值得带回家的物件</h2>
                    <p class="section-desc">
                        <%= (category != null || searchKeyword != null)
                                ? "当前为筛选结果，可在商品列表中继续调整分类。"
                                : "每一件都由编辑实际体验后选出，按使用场景排序。" %>
                    </p>
                </div>
                <a href="product?action=list" class="section-link">全部商品 <i class="fas fa-arrow-right"></i></a>
            </div>

            <div class="product-grid">
                <%
                    // 遍历商品列表
                    if (products != null && !products.isEmpty()) {
                        int homeCardIndex = 0;
                        for (Product product : products) {
                            if (homeCardIndex >= 8) {
                                break;
                            }
                            homeCardIndex++;
                %>
                <article class="product-card">
                    <a href="product?action=detail&amp;id=<%= product.getId() %>" class="product-image" aria-label="<%= product.getName() %>">
                        <img src="images/<%= product.getSafeImageUrl() %>" alt="<%= product.getName() %>">
                    </a>
                    <div class="product-info">
                        <span class="product-cat"><%= product.getCategory() != null ? product.getCategory() : "生活选物" %></span>
                        <h3 class="product-name"><%= product.getName() %></h3>
                        <p class="product-desc"><%= product.getDescription() %></p>
                        <div class="product-price">¥<%= String.format("%.2f", product.getPriceDouble()) %></div>
                        <div class="product-actions">
                            <a href="product?action=detail&amp;id=<%= product.getId() %>" class="btn-detail">查看详情</a>

                            <%--加入购物车的表单 --%>
                            <form action="cart" method="post" class="add-to-cart-form">
                                <input type="hidden" name="action" value="add">
                                <input type="hidden" name="productId" value="<%= product.getId() %>">
                                <input type="hidden" name="quantity" value="1" class="quantity-input">
                                <input type="hidden" name="stock" value="<%= product.getStock() %>" class="stock-input">
                                <button type="submit" class="btn-add-cart" onclick="return checkStockAndAdd(this)">
                                    <i class="fas fa-cart-plus"></i> 加入购物车
                                </button>
                            </form>
                        </div>
                    </div>
                </article>
                <%
                        }
                    } else {
                %>
                <div class="no-products">
                    <p>没有找到相关商品</p>
                    <a href="index.jsp">返回首页</a>
                </div>
                <% } %>
            </div>
        </section>

        <!-- 本周促销 -->
        <section class="container section">
            <div class="section-head">
                <div class="section-head-copy">
                    <span class="eyebrow">Weekly Edit · 本周专题</span>
                    <h2 class="section-title">三件值得认真看看的新品</h2>
                    <p class="section-desc">不堆参数，只说清楚它适合谁、能解决什么问题。</p>
                </div>
            </div>

            <div class="promo-grid">
                <a href="product?action=detail&amp;id=16" class="promo-card">
                    <div class="promo-media">
                        <img src="images/redmi.jpg" alt="红米手机促销"
                             onerror="this.src='images/default-carousel.png'; this.alt='默认图片';">
                    </div>
                    <div class="promo-body">
                        <span class="promo-kicker">01 · 日常影像</span>
                        <h3>红米影像手机</h3>
                        <p>把旗舰级的影像体验，放进更日常的预算里。</p>
                        <span class="promo-link">去看看 <i class="fas fa-arrow-right"></i></span>
                    </div>
                </a>
                <a href="product?action=detail&amp;id=17" class="promo-card">
                    <div class="promo-media">
                        <img src="images/ipoo15.jpg" alt="iQOO15 促销"
                             onerror="this.src='images/default-carousel.png'; this.alt='默认图片';">
                    </div>
                    <div class="promo-body">
                        <span class="promo-kicker">02 · 性能旗舰</span>
                        <h3>iQOO 15</h3>
                        <p>为游戏与高强度使用留一点余量，也为热爱留一点速度。</p>
                        <span class="promo-link">去看看 <i class="fas fa-arrow-right"></i></span>
                    </div>
                </a>
                <a href="product?action=detail&amp;id=18" class="promo-card">
                    <div class="promo-media">
                        <img src="images/huaweimate80.jpg" alt="华为 Mate80 促销"
                             onerror="this.src='images/default-carousel.png'; this.alt='默认图片';">
                    </div>
                    <div class="promo-body">
                        <span class="promo-kicker">03 · 生态协作</span>
                        <h3>华为 Mate 80</h3>
                        <p>让手机、平板与电脑安静地协作，工作流更顺手。</p>
                        <span class="promo-link">去看看 <i class="fas fa-arrow-right"></i></span>
                    </div>
                </a>
            </div>
        </section>
    </main>

    <!-- 品牌故事 -->
    <section class="story">
        <div class="story-inner">
            <div>
                <span class="eyebrow">Our Way of Choosing · 选物方式</span>
                <h2 class="story-quote">少一点选择，<br>多一点<em>确定</em>。</h2>
                <p class="story-sign">Shopping · Since 2025</p>
            </div>
            <div class="story-text">
                <p>
                    Shopping 不是一个什么都卖的仓库。我们更像一家慢慢经营的生活买手店：
                    先问一件东西能不能被长期使用，再问它是否好看，最后才看价格。
                </p>
                <p>
                    我们相信，好的物件不需要大声吆喝。它会在每天的使用里，安静地证明自己。
                </p>
                <ul class="story-list">
                    <li><span>01</span> 先看材质与做工，再看参数与包装。</li>
                    <li><span>02</span> 只上架编辑自己愿意带回家的商品。</li>
                    <li><span>03</span> 价格透明，售后清楚，不制造焦虑式促销。</li>
                </ul>
            </div>
        </div>
    </section>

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
    // 检查库存和用户登录状态
    function checkStockAndAdd(button) {
        const form = button.closest('.add-to-cart-form');
        const stock = parseInt(form.querySelector('.stock-input').value);
        
        if (stock <= 0) {
            alert('该商品已缺货，无法添加到购物车！');
            return false;
        }
        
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
