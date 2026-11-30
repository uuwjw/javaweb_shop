<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");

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
    <title>用户注册 - Shopping 生活选物</title>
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
                <p class="eyebrow" style="color:#B9BDAA;">Join Us</p>
                <h2 class="auth-brand-quote">少一点选择，<br>多一点<em>确定</em>。</h2>
            </div>
            <span class="auth-brand-note">Life &amp; Objects · Since 2025</span>
        </aside>

        <div class="auth-form-panel">
            <div class="auth-head">
                <span class="eyebrow">Create Account</span>
                <h1>创建新账户</h1>
                <p>加入 Shopping，把真正好用的物件带回家。</p>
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

            <form action="user" method="post" id="registerForm">
                <input type="hidden" name="action" value="register">

                <div class="form-row">
                    <div class="form-group">
                        <label for="username" class="required">用户名</label>
                        <input type="text" id="username" name="username" class="form-control"
                               placeholder="请输入用户名" required>
                        <div class="error-message" id="usernameError">用户名至少3个字符，只能包含字母、数字和下划线</div>
                    </div>

                    <div class="form-group">
                        <label for="email" class="required">邮箱</label>
                        <input type="email" id="email" name="email" class="form-control"
                               placeholder="请输入邮箱" required>
                        <div class="error-message" id="emailError">请输入有效的邮箱地址</div>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="password" class="required">密码</label>
                        <input type="password" id="password" name="password" class="form-control"
                               placeholder="请输入密码" required>
                        <div class="error-message" id="passwordError">密码至少6位，必须包含字母和数字</div>
                        <div class="password-strength">
                            <div class="password-strength-bar" id="passwordStrength"></div>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="confirmPassword" class="required">确认密码</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control"
                               placeholder="请再次输入密码" required>
                        <div class="error-message" id="confirmPasswordError">两次输入的密码不一致</div>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="phone">手机号</label>
                        <input type="tel" id="phone" name="phone" class="form-control"
                               placeholder="请输入手机号">
                        <div class="error-message" id="phoneError">请输入有效的手机号</div>
                    </div>
                </div>

                <div class="form-group full-width">
                    <label for="address">收货地址</label>
                    <textarea id="address" name="address" class="form-control"
                              placeholder="请输入收货地址" rows="3"></textarea>
                </div>

                <div class="terms">
                    <input type="checkbox" id="agreeTerms" name="agreeTerms" required>
                    <label for="agreeTerms">我已阅读并同意 <a href="#">服务条款</a> 和 <a href="#">隐私政策</a></label>
                    <div class="error-message" id="termsError">请同意服务条款和隐私政策</div>
                </div>

                <button type="submit" class="btn-auth" id="submitBtn">
                    <i class="fas fa-user-plus"></i> 注册账户
                </button>
            </form>

            <div class="auth-links">
                <p>已有账户？ <a href="login.jsp">立即登录</a></p>
                <p><a href="index.jsp"><i class="fas fa-home"></i> 返回首页</a></p>
            </div>
        </div>
    </div>

<script>
    // 表单验证
    document.getElementById('registerForm').addEventListener('submit', function(e) {
        e.preventDefault();

        var isValid = validateForm();

        if (isValid) {
            this.submit();
        }
    });

    // 实时验证
    document.getElementById('username').addEventListener('blur', validateUsername);
    document.getElementById('email').addEventListener('blur', validateEmail);
    document.getElementById('password').addEventListener('input', validatePassword);
    document.getElementById('confirmPassword').addEventListener('blur', validateConfirmPassword);
    document.getElementById('phone').addEventListener('blur', validatePhone);

    function validateForm() {
        var isValid = true;

        isValid = validateUsername() && isValid;
        isValid = validateEmail() && isValid;
        isValid = validatePassword() && isValid;
        isValid = validateConfirmPassword() && isValid;
        isValid = validatePhone() && isValid;

        var agreeTerms = document.getElementById('agreeTerms').checked;
        if (!agreeTerms) {
            document.getElementById('termsError').style.display = 'block';
            isValid = false;
        } else {
            document.getElementById('termsError').style.display = 'none';
        }

        return isValid;
    }

    function validateUsername() {
        var username = document.getElementById('username').value.trim();
        var errorElement = document.getElementById('usernameError');
        var inputElement = document.getElementById('username');

        if (!username) {
            showError(inputElement, errorElement, '用户名不能为空');
            return false;
        }

        if (username.length < 3) {
            showError(inputElement, errorElement, '用户名至少3个字符');
            return false;
        }

        if (!/^[a-zA-Z0-9_]+$/.test(username)) {
            showError(inputElement, errorElement, '用户名只能包含字母、数字和下划线');
            return false;
        }

        hideError(inputElement, errorElement);
        return true;
    }

    function validateEmail() {
        var email = document.getElementById('email').value.trim();
        var errorElement = document.getElementById('emailError');
        var inputElement = document.getElementById('email');

        if (!email) {
            showError(inputElement, errorElement, '邮箱不能为空');
            return false;
        }

        var emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!emailRegex.test(email)) {
            showError(inputElement, errorElement, '请输入有效的邮箱地址');
            return false;
        }

        hideError(inputElement, errorElement);
        return true;
    }

    function validatePassword() {
        var password = document.getElementById('password').value;
        var errorElement = document.getElementById('passwordError');
        var inputElement = document.getElementById('password');
        var strengthBar = document.getElementById('passwordStrength');

        if (!password) {
            showError(inputElement, errorElement, '密码不能为空');
            strengthBar.className = 'password-strength-bar';
            return false;
        }

        if (password.length < 6) {
            showError(inputElement, errorElement, '密码至少6位');
            strengthBar.className = 'password-strength-bar strength-weak';
            return false;
        }

        var hasLetter = /[a-zA-Z]/.test(password);
        var hasNumber = /[0-9]/.test(password);

        if (!hasLetter || !hasNumber) {
            showError(inputElement, errorElement, '密码必须包含字母和数字');
            strengthBar.className = 'password-strength-bar strength-medium';
            return false;
        }

        hideError(inputElement, errorElement);

        // 密码强度
        if (password.length >= 10 && hasLetter && hasNumber && /[!@#$%^&*]/.test(password)) {
            strengthBar.className = 'password-strength-bar strength-strong';
        } else if (password.length >= 8 && hasLetter && hasNumber) {
            strengthBar.className = 'password-strength-bar strength-medium';
        } else {
            strengthBar.className = 'password-strength-bar strength-weak';
        }

        return true;
    }

    function validateConfirmPassword() {
        var password = document.getElementById('password').value;
        var confirmPassword = document.getElementById('confirmPassword').value;
        var errorElement = document.getElementById('confirmPasswordError');
        var inputElement = document.getElementById('confirmPassword');

        if (!confirmPassword) {
            showError(inputElement, errorElement, '请确认密码');
            return false;
        }

        if (password !== confirmPassword) {
            showError(inputElement, errorElement, '两次输入的密码不一致');
            return false;
        }

        hideError(inputElement, errorElement);
        return true;
    }

    function validatePhone() {
        var phone = document.getElementById('phone').value.trim();
        var errorElement = document.getElementById('phoneError');
        var inputElement = document.getElementById('phone');

        if (!phone) {
            hideError(inputElement, errorElement);
            return true;
        }

        var phoneRegex = /^1[3-9]\d{9}$/;
        if (!phoneRegex.test(phone)) {
            showError(inputElement, errorElement, '请输入有效的手机号');
            return false;
        }

        hideError(inputElement, errorElement);
        return true;
    }

    function showError(inputElement, errorElement, message) {
        inputElement.classList.add('error');
        errorElement.textContent = message;
        errorElement.style.display = 'block';
    }

    function hideError(inputElement, errorElement) {
        inputElement.classList.remove('error');
        errorElement.style.display = 'none';
    }

    // 密码显示/隐藏切换
    var passwordField = document.getElementById('password');
    var confirmPasswordField = document.getElementById('confirmPassword');

    function addPasswordToggle(field) {
        var toggle = document.createElement('span');
        toggle.innerHTML = '<i class="fas fa-eye"></i>';
        toggle.style.cssText = 'position: absolute; right: 12px; top: 50%; transform: translateY(-50%); cursor: pointer; color: #999;';

        field.parentNode.style.position = 'relative';
        field.parentNode.appendChild(toggle);

        toggle.addEventListener('click', function() {
            var type = field.getAttribute('type') === 'password' ? 'text' : 'password';
            field.setAttribute('type', type);
            this.innerHTML = type === 'password' ? '<i class="fas fa-eye"></i>' : '<i class="fas fa-eye-slash"></i>';
        });
    }

    addPasswordToggle(passwordField);
    addPasswordToggle(confirmPasswordField);

    // 检查用户名是否已存在
    document.getElementById('username').addEventListener('blur', function() {
        var username = this.value.trim();
        if (username && username.length >= 3) {
            checkUsernameExists(username);
        }
    });

    function checkUsernameExists(username) {
        // 这里可以使用AJAX检查用户名是否已存在
        // 由于是示例，我们只做客户端验证
        var xhr = new XMLHttpRequest();
        xhr.open('POST', 'user?action=checkUsername', true);
        xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
        xhr.onload = function() {
            if (xhr.status === 200) {
                var response = JSON.parse(xhr.responseText);
                if (response.exists) {
                    showError(document.getElementById('username'),
                        document.getElementById('usernameError'),
                        '用户名已存在');
                }
            }
        };
        xhr.send('username=' + encodeURIComponent(username));
    }
</script>
</body>
</html>
