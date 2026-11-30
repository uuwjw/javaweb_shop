<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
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
    <title>个人中心 - ShopOnline</title>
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
        
        .form-section {
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 1px solid #eee;
        }
        
        .form-section:last-child {
            border-bottom: none;
            margin-bottom: 0;
            padding-bottom: 0;
        }
        
        .order-history {
            margin-top: 30px;
        }
        
        .order-item {
            padding: 15px;
            border: 1px solid #eee;
            border-radius: 4px;
            margin-bottom: 15px;
        }
        
        .order-header {
            display: flex;
            justify-content: space-between;
            margin-bottom: 10px;
        }
        
        .order-number {
            font-weight: bold;
            color: #ff6b6b;
        }
        
        .order-status {
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            background: #f0f2f5;
        }
        
        .order-products {
            color: #666;
            font-size: 14px;
        }
        
        .order-total {
            text-align: right;
            margin-top: 10px;
            font-weight: bold;
        }
        
        /* 订单状态样式 */
        .status-pending { background: #fffbe6; color: #faad14; border: 1px solid #ffe58f; }
        .status-processing { background: #e6f7ff; color: #1890ff; border: 1px solid #91d5ff; }
        .status-shipped { background: #f9f0ff; color: #722ed1; border: 1px solid #d3adf7; }
        .status-delivered { background: #f6ffed; color: #52c41a; border: 1px solid #b7eb8f; }
        .status-cancelled { background: #fff2f0; color: #ff4d4f; border: 1px solid #ffccc7; }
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
                <li><a href="#profile" class="active"><i class="fas fa-user-circle"></i> 个人资料</a></li>
                <!-- <li><a href="#orders"><i class="fas fa-shopping-bag"></i> 我的订单</a></li> -->
                <li><a href="user?action=addresses"><i class="fas fa-map-marker-alt"></i> 收货地址</a></li>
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
            
            <!-- 个人资料部分 -->
            <div id="profile-section">
                <h2 class="profile-title">个人资料</h2>
                
                <!-- 基本信息 -->
                <div class="form-section">
                    <h3>基本信息</h3>
                    <form action="user" method="post">
                        <input type="hidden" name="action" value="update">
                        
                        <div class="form-group">
                            <label>用户名</label>
                            <input type="text" class="form-control" value="<%= user.getUsername() %>" readonly>
                            <small style="color: #999;">用户名创建后不可修改</small>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label>邮箱</label>
                                <input type="email" name="email" class="form-control" value="<%= user.getEmail() %>" required>
                            </div>
                            
                            <div class="form-group">
                                <label>手机号</label>
                                <input type="tel" name="phone" class="form-control" value="<%= user.getPhone() != null ? user.getPhone() : "" %>">
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label>收货地址</label>
                            <textarea name="address" class="form-control" rows="3"><%= user.getAddress() != null ? user.getAddress() : "" %></textarea>
                        </div>
                        
                        <button type="submit" class="btn-primary">保存修改</button>
                        <button type="reset" class="btn-secondary">重置</button>
                    </form>
                </div>
                
                <!-- 修改密码 -->
                <div class="form-section">
                    <h3>修改密码</h3>
                    <form action="user" method="post" id="passwordForm">
                        <input type="hidden" name="action" value="updatePassword">
                        
                        <div class="form-group">
                            <label>当前密码</label>
                            <input type="password" name="currentPassword" class="form-control" required>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label>新密码</label>
                                <input type="password" name="newPassword" class="form-control" required>
                            </div>
                            
                            <div class="form-group">
                                <label>确认新密码</label>
                                <input type="password" name="confirmPassword" class="form-control" required>
                            </div>
                        </div>
                        
                        <button type="submit" class="btn-primary">修改密码</button>
                    </form>
                </div>
            </div>
            
            <!-- 我的订单部分已移除 -->
        </div>
    </div>
    
    <script>
        // 表单验证
        document.getElementById('passwordForm').addEventListener('submit', function(e) {
            var newPassword = document.getElementsByName('newPassword')[0].value;
            var confirmPassword = document.getElementsByName('confirmPassword')[0].value;
            
            if (newPassword !== confirmPassword) {
                e.preventDefault();
                alert('两次输入的密码不一致');
                return false;
            }
            
            if (newPassword.length < 6) {
                e.preventDefault();
                alert('新密码至少6位');
                return false;
            }
        });
        
        // 侧边栏菜单切换
        document.querySelectorAll('.sidebar-menu a').forEach(function(link) {
            link.addEventListener('click', function(e) {
                // 移除所有active类
                document.querySelectorAll('.sidebar-menu a').forEach(function(item) {
                    item.classList.remove('active');
                });
                
                // 添加当前active类
                this.classList.add('active');
                
                // 获取链接的href属性
                var href = this.getAttribute('href');
                
                // 如果是页面内锚点链接，则切换显示的内容区域
                if (href.startsWith('#')) {
                    e.preventDefault();
                    
                    // 切换显示的内容区域
                    var target = href.substring(1);
                    
                    // 隐藏所有内容区域
                    document.getElementById('profile-section').style.display = 'none';
                    // document.getElementById('orders-section').style.display = 'none';
                    
                    // 显示对应的内容区域
                    if (target === 'profile') {
                        document.getElementById('profile-section').style.display = 'block';
                    }
                    // else if (target === 'orders') {
                    //     document.getElementById('orders-section').style.display = 'block';
                    // }
                }
                // 如果是外部链接，则让浏览器正常跳转
            });
        });
        
        // 页面加载时根据URL锚点显示相应内容
        document.addEventListener('DOMContentLoaded', function() {
            // 隐藏所有内容区域
            document.getElementById('profile-section').style.display = 'none';
            // document.getElementById('orders-section').style.display = 'none';
            
            // 获取URL中的锚点
            var hash = window.location.hash;
            
            // 根据锚点显示相应内容
            // if (hash === '#orders') {
            //     document.getElementById('orders-section').style.display = 'block';
            //     
            //     // 更新侧边栏激活状态
            //     document.querySelectorAll('.sidebar-menu a').forEach(function(item) {
            //         item.classList.remove('active');
            //     });
            //     document.querySelector('a[href="#orders"]').classList.add('active');
            // } else {
                // 默认显示个人资料
                document.getElementById('profile-section').style.display = 'block';
                
                // 更新侧边栏激活状态
                document.querySelectorAll('.sidebar-menu a').forEach(function(item) {
                    item.classList.remove('active');
                });
                document.querySelector('a[href="#profile"]').classList.add('active');
            // }
        });
    </script>
</body>
</html>