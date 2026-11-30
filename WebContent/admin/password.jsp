<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="admin" value="${sessionScope.adminUser}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>修改管理员密码 - Shopping 管理后台</title>
    <link rel="stylesheet" href="${ctx}/css/admin.css">
</head>
<body class="admin-login-page">
    <aside class="admin-login-brand">
        <div class="brand-row">
            <span class="brand-mark">S</span>
            <span class="brand-text" style="display:flex;flex-direction:column;line-height:1.2;">
                <span style="font-family:var(--font-display);font-size:17px;color:#F4EFE5;">Shopping</span>
                <span style="font-family:var(--font-mono);font-size:10px;letter-spacing:0.22em;color:#9BA192;text-transform:uppercase;">Admin Console</span>
            </span>
        </div>

        <div>
            <p class="mono" style="color:#B9BDAA;margin-bottom:18px;">Security First</p>
            <h1>先改密码，<br>再开始<em>管理</em>。</h1>
            <p class="brand-desc">
                这是首次登录或密码已重置。为保障账号安全，请先设置新的管理员密码。
                完成修改后即可进入后台。
            </p>
        </div>

        <span class="brand-foot">Life &amp; Objects · Since 2025</span>
    </aside>

    <div class="admin-login-panel">
        <div class="admin-login-card">
            <span class="eyebrow">Change Password</span>
            <h2>修改管理员密码</h2>
            <p class="login-desc">
                当前账号：<strong><c:out value="${empty admin.username ? '管理员' : admin.username}"/></strong>
            </p>

            <c:if test="${not empty errorMessage}">
                <div class="admin-alert error">
                    <span class="alert-dot"></span>
                    <span><c:out value="${errorMessage}"/></span>
                </div>
            </c:if>

            <form action="${ctx}/admin/password" method="post" autocomplete="off">
                <div class="form-field">
                    <label for="currentPassword">当前密码</label>
                    <input type="password" id="currentPassword" name="currentPassword"
                           maxlength="100" placeholder="请输入当前密码" required autofocus>
                </div>
                <div class="form-field">
                    <label for="newPassword">新密码</label>
                    <input type="password" id="newPassword" name="newPassword"
                           minlength="8" maxlength="100" placeholder="至少 8 位" required>
                </div>
                <div class="form-field">
                    <label for="confirmPassword">确认新密码</label>
                    <input type="password" id="confirmPassword" name="confirmPassword"
                           minlength="8" maxlength="100" placeholder="再次输入新密码" required>
                </div>
                <button type="submit" class="btn btn-primary">保存新密码并进入后台</button>
            </form>

            <a class="back-link" href="${ctx}/admin/logout">退出登录</a>
        </div>
    </div>

    <script src="${ctx}/js/admin.js"></script>
</body>
</html>
