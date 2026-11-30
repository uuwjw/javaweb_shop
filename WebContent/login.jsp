<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");
    String redirectUrl = request.getParameter("redirect");
    
    // 如果用户已登录，重定向到首页
    if (session.getAttribute("user") != null) {
        response.sendRedirect("index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>用户登录 - Shopping 生活选物</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/theme.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="auth-page">
    <div class="auth-shell">
        <aside class="auth-brand">
            <div class="nav-brand">
                <a href="index.jsp">
                    <span class="brand-mark">S</span>
                    <span class="brand-name">Shopping</span>
                </a>
            </div>
            <div>
                <p class="eyebrow" style="color:#B9BDAA;">Welcome Back</p>
                <h2 class="auth-brand-quote">把日常，<br>过成<em>喜欢</em>的样子。</h2>
            </div>
            <span class="auth-brand-note">Life &amp; Objects · Since 2025</span>
        </aside>

        <div class="auth-form-panel">
            <div class="auth-head">
                <span class="eyebrow">Sign In</span>
                <h1>登录账户</h1>
                <p>欢迎回来，继续挑选喜欢的生活物件。</p>
            </div>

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
            
            <form action="user" method="post" id="loginForm">
                <input type="hidden" name="action" value="login">
                <% if (redirectUrl != null) { %>
                    <input type="hidden" name="redirect" value="<%= redirectUrl %>">
                <% } %>

                <div class="form-group">
                    <label for="username"><i class="fas fa-user"></i> 用户名</label>
                    <input type="text" id="username" name="username" class="form-control" 
                           placeholder="请输入用户名" required autofocus>
                </div>
                
                <div class="form-group">
                    <label for="password"><i class="fas fa-lock"></i> 密码</label>
                    <input type="password" id="password" name="password" class="form-control" 
                           placeholder="请输入密码" required>
                </div>
                
                <div class="remember-forgot">
                    <div class="remember-me">
                        <input type="checkbox" id="remember" name="remember">
                        <label for="remember">记住我</label>
                    </div>
                    <a href="forgot-password.jsp" class="forgot-password">忘记密码？</a>
                </div>
                
                <button type="submit" class="btn-auth">
                    <i class="fas fa-sign-in-alt"></i> 登录
                </button>
            </form>
            
            <div class="auth-links">
                <p>还没有账户？ <a href="register.jsp">立即注册</a></p>
                <p><a href="index.jsp"><i class="fas fa-home"></i> 返回首页</a></p>
            </div>
        </div>
    </div>
    
    <script>
        // 表单验证
        document.getElementById('loginForm').addEventListener('submit', function(e) {
            var username = document.getElementById('username').value.trim();
            var password = document.getElementById('password').value.trim();
            
            if (!username) {
                e.preventDefault();
                alert('请输入用户名');
                return false;
            }
            
            if (!password) {
                e.preventDefault();
                alert('请输入密码');
                return false;
            }
            
            // 简单验证密码长度
            if (password.length < 6) {
                e.preventDefault();
                alert('密码长度至少6位');
                return false;
            }
        });
        
        // 记住我功能
        window.onload = function() {
            var remember = localStorage.getItem('remember');
            var username = localStorage.getItem('username');
            
            if (remember === 'true' && username) {
                document.getElementById('username').value = username;
                document.getElementById('remember').checked = true;
            }
        };
        
        document.getElementById('loginForm').addEventListener('submit', function() {
            var remember = document.getElementById('remember').checked;
            var username = document.getElementById('username').value;
            
            if (remember) {
                localStorage.setItem('remember', 'true');
                localStorage.setItem('username', username);
            } else {
                localStorage.removeItem('remember');
                localStorage.removeItem('username');
            }
        });
        
        // 显示/隐藏密码
        var passwordField = document.getElementById('password');
        var togglePassword = document.createElement('span');
        togglePassword.innerHTML = '<i class="fas fa-eye"></i>';
        // 调整位置：减少right值，避免超出输入框
        togglePassword.style.cssText = 'position: absolute; right: 15px; top: 75%; transform: translateY(-50%); cursor: pointer; color: #999;';
        
        passwordField.parentNode.style.position = 'relative';
        passwordField.parentNode.appendChild(togglePassword);
        
        togglePassword.addEventListener('click', function() {
            var type = passwordField.getAttribute('type') === 'password' ? 'text' : 'password';
            passwordField.setAttribute('type', type);
            this.innerHTML = type === 'password' ? '<i class="fas fa-eye"></i>' : '<i class="fas fa-eye-slash"></i>';
        });
    </script>
</body>
</html>
