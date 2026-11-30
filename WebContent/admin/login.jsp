<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>管理员登录 - Shopping 管理后台</title>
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
            <p class="mono" style="color:#B9BDAA;margin-bottom:18px;">Store Management</p>
            <h1>把每一件好物，<br>送到<em>对</em>的人手里。</h1>
            <p class="brand-desc">
                在这里管理商品、订单与用户，查看真实经营数据。
                后台仅对管理员开放，普通用户无法访问。
            </p>
        </div>

        <span class="brand-foot">Life &amp; Objects · Since 2025</span>
    </aside>

    <div class="admin-login-panel">
        <div class="admin-login-card">
            <span class="eyebrow">Admin Sign In</span>
            <h2>管理员登录</h2>
            <p class="login-desc">请输入管理员账号与密码进入管理后台。</p>

            <c:if test="${not empty errorMessage}">
                <div class="admin-alert error">
                    <span class="alert-dot"></span>
                    <span><c:out value="${errorMessage}"/></span>
                </div>
            </c:if>

            <form action="${ctx}/admin/login" method="post" autocomplete="off">
                <div class="form-field">
                    <label for="username">用户名</label>
                    <input type="text" id="username" name="username" maxlength="50"
                           placeholder="请输入管理员用户名" required autofocus>
                </div>
                <div class="form-field">
                    <label for="password">密码</label>
                    <input type="password" id="password" name="password" maxlength="100"
                           placeholder="请输入管理员密码" required>
                </div>
                <button type="submit" class="btn btn-primary">登录后台</button>
            </form>

            <a class="back-link" href="${ctx}/index.jsp">返回商城首页</a>

            <div class="admin-login-note">
                初始管理员账号请查看部署说明。首次登录后必须修改密码。
            </div>
        </div>
    </div>

    <script src="${ctx}/js/admin.js"></script>
</body>
</html>
