<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%
    // 检查用户是否登录
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    com.shopping.model.User user = (com.shopping.model.User) session.getAttribute("user");
    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>收货地址管理 - ShopOnline</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/theme.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .profile-container {
            max-width: 1200px;
            margin: 20px auto;
            padding: 20px;
            display: flex;
            gap: 20px;
        }
        
        .profile-sidebar {
            width: 250px;
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            padding: 20px;
        }
        
        .profile-content {
            flex: 1;
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            padding: 30px;
        }
        
        .user-info {
            text-align: center;
            margin-bottom: 20px;
        }
        
        .user-avatar {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: linear-gradient(135deg, #ff6b6b 0%, #ee5a52 100%);
            margin: 0 auto 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 40px;
            color: white;
        }
        
        .user-name {
            font-size: 18px;
            font-weight: bold;
            margin-bottom: 5px;
        }
        
        .user-email {
            color: #666;
            font-size: 14px;
        }
        
        .sidebar-menu {
            list-style: none;
            padding: 0;
            margin: 0;
        }
        
        .sidebar-menu li {
            margin-bottom: 5px;
        }
        
        .sidebar-menu a {
            display: block;
            padding: 10px 15px;
            color: #333;
            text-decoration: none;
            border-radius: 4px;
            transition: background 0.3s;
        }
        
        .sidebar-menu a:hover,
        .sidebar-menu a.active {
            background: #f0f2f5;
            color: #ff6b6b;
        }
        
        .sidebar-menu i {
            width: 20px;
            margin-right: 10px;
            text-align: center;
        }
        
        .profile-title {
            font-size: 24px;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 1px solid #eee;
            color: #333;
        }
        
        .alert {
            padding: 12px 15px;
            border-radius: 4px;
            margin-bottom: 20px;
            font-size: 14px;
        }
        
        .alert-error {
            background: #fff1f0;
            border: 1px solid #ffccc7;
            color: #ff4d4f;
        }
        
        .alert-success {
            background: #f6ffed;
            border: 1px solid #b7eb8f;
            color: #52c41a;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #555;
            font-weight: 500;
        }
        
        .form-control {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
        }
        
        .form-row {
            display: flex;
            gap: 15px;
        }
        
        .form-row .form-group {
            flex: 1;
        }
        
        .btn-primary {
            padding: 10px 20px;
            background: #ff6b6b;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
        }
        
        .btn-secondary {
            padding: 10px 20px;
            background: #f5f5f5;
            color: #666;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            margin-left: 10px;
        }
        
        .address-list {
            margin-top: 20px;
        }
        
        .address-item {
            padding: 15px;
            border: 1px solid #eee;
            border-radius: 4px;
            margin-bottom: 15px;
            position: relative;
        }
        
        .address-header {
            display: flex;
            justify-content: space-between;
            margin-bottom: 10px;
        }
        
        .address-default {
            background: #e6f7ff;
            color: #1890ff;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 12px;
        }
        
        .address-details {
            color: #666;
            font-size: 14px;
            line-height: 1.5;
        }
        
        .address-actions {
            text-align: right;
            margin-top: 10px;
        }
        
        .btn-small {
            padding: 5px 10px;
            font-size: 12px;
            margin-left: 5px;
        }
        
        .btn-danger {
            background: #ff4d4f;
            color: white;
        }
        
        .btn-edit {
            background: #1890ff;
            color: white;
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

    <div class="profile-container">
        <!-- 侧边栏 -->
        <div class="profile-sidebar">
            <div class="user-info">
                <div class="user-avatar">
                    <i class="fas fa-user"></i>
                </div>
                <div class="user-name"><%= user.getUsername() %></div>
                <div class="user-email"><%= user.getEmail() %></div>
            </div>
            
            <ul class="sidebar-menu">
                <li><a href="user"><i class="fas fa-user-circle"></i> 个人资料</a></li>
                <!-- <li><a href="order"><i class="fas fa-shopping-bag"></i> 我的订单</a></li> -->
                <li><a href="user?action=addresses" class="active"><i class="fas fa-map-marker-alt"></i> 收货地址</a></li>
                <li><a href="user?action=security"><i class="fas fa-shield-alt"></i> 账户安全</a></li>
            </ul>
        </div>
        
        <!-- 主要内容 -->
        <div class="profile-content">
            <% if (errorMessage != null) { %>
                <div class="alert alert-error">
                    <i class="fas fa-exclamation-circle"></i> <%= errorMessage %>
                </div>
            <% } %>
            
            <% if (successMessage != null) { %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i> <%= successMessage %>
                </div>
            <% } %>
            
            <h2 class="profile-title">收货地址管理</h2>
            
            <!-- 添加地址表单 -->
            <div class="form-section">
                <h3><i class="fas fa-plus-circle"></i> 添加新地址</h3>
                <form action="user" method="post">
                    <input type="hidden" name="action" value="addAddress">
                    
                    <div class="form-group">
                        <label>收货人姓名</label>
                        <input type="text" name="receiver" class="form-control" required>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label>联系电话</label>
                            <input type="tel" name="phone" class="form-control" required>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label>详细地址</label>
                        <textarea name="address" class="form-control" rows="3" placeholder="请输入详细地址，包括省市区、街道、门牌号等" required></textarea>
                    </div>
                    
                    <button type="submit" class="btn-primary">保存地址</button>
                </form>
            </div>
            
            <!-- 地址列表 -->
            <div class="address-list">
                <h3><i class="fas fa-map-marker-alt"></i> 我的地址</h3>
                
                <% if (user.getAddress() != null && !user.getAddress().isEmpty()) { %>
                    <div class="address-item">
                        <div class="address-header">
                            <span class="address-default">默认地址</span>
                        </div>
                        <div class="address-details">
                            <%= user.getAddress() %>
                        </div>
                        <div class="address-actions">
                            <form action="user" method="post" style="display: inline;">
                                <input type="hidden" name="action" value="deleteAddress">
                                <button type="submit" class="btn-small btn-danger" onclick="return confirm('确定要删除这个地址吗？')">
                                    <i class="fas fa-trash"></i> 删除
                                </button>
                            </form>
                        </div>
                    </div>
                <% } else { %>
                    <div style="text-align: center; padding: 30px; color: #999;">
                        <i class="fas fa-map-marker-alt" style="font-size: 48px; margin-bottom: 20px;"></i>
                        <h3>暂无收货地址</h3>
                        <p>请添加您的第一个收货地址</p>
                    </div>
                <% } %>
            </div>
        </div>
    </div>
    
    <script>
        // 侧边栏菜单切换
        document.querySelectorAll('.sidebar-menu a').forEach(function(link) {
            link.addEventListener('click', function(e) {
                // 移除所有active类
                document.querySelectorAll('.sidebar-menu a').forEach(function(item) {
                    item.classList.remove('active');
                });
                
                // 添加当前active类
                this.classList.add('active');
            });
        });
    </script>
</body>
</html>