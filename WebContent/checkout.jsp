<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>结算页面 - 确认订单</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "Microsoft YaHei", sans-serif;
        }
        body {
            background-color: #f5f5f5;
            padding: 20px;
        }
        .container {
            width: 1000px;
            margin: 0 auto;
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .header {
            font-size: 24px;
            font-weight: bold;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
        }
        .section {
            margin: 20px 0;
            padding: 15px;
            background: #f9f9f9;
            border-radius: 4px;
        }
        .section-title {
            font-size: 16px;
            font-weight: bold;
            margin-bottom: 10px;
        }
        .cart-items {
            width: 100%;
            border-collapse: collapse;
            margin: 20px 0;
        }
        .cart-items th, .cart-items td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #eee;
        }
        .cart-items th {
            background-color: #f9f9f9;
            font-weight: bold;
        }
        .cart-items .product-name {
            max-width: 300px;
        }
        .cart-items .quantity {
            text-align: center;
        }
        .cart-items .price {
            text-align: right;
        }
        .total-section {
            text-align: right;
            font-size: 18px;
            font-weight: bold;
            margin: 20px 0;
            padding-top: 15px;
            border-top: 2px solid #eee;
        }
        .btn-submit {
            background-color: #ff4400;
            color: white;
            border: none;
            padding: 12px 30px;
            font-size: 16px;
            border-radius: 4px;
            cursor: pointer;
        }
        .btn-submit:hover {
            background-color: #e63e00;
        }
        .error-message {
            color: #ff4400;
            margin: 10px 0;
            padding: 10px;
            background: #fff0eb;
            border-radius: 4px;
        }
        .back-link {
            display: inline-block;
            margin-top: 20px;
            color: #0066cc;
            text-decoration: none;
        }
        .back-link:hover {
            text-decoration: underline;
        }
        .items-title {
            font-size: 18px;
            font-weight: bold;
            margin: 20px 0 10px 0;
        }
    </style>
</head>
<body>
<div class="container">
    <div class="header">确认订单信息</div>

    <%-- 错误提示 --%>
    <c:if test="${not empty errorMessage}">
        <div class="error-message">${errorMessage}</div>
    </c:if>

    <%-- 收货地址表单 --%>
    <form action="${pageContext.request.contextPath}/order?action=create" method="post">
        <%-- 如果是立即购买，添加隐藏字段 --%>
        <c:if test="${isBuyNow}">
            <input type="hidden" name="productId" value="${cartItems[0].productId}">
            <input type="hidden" name="quantity" value="${cartItems[0].quantity}">
        </c:if>

        <div class="section">
            <div class="section-title">收货地址</div>
            <textarea name="address" rows="3" cols="80" required placeholder="请输入详细收货地址（省/市/区/街道/门牌号）"><c:if test="${not empty user.address}">${user.address}</c:if></textarea>
        </div>

        <%-- 购物车商品列表 --%>
        <div class="items-title">商品清单</div>
        <table class="cart-items">
            <thead>
            <tr>
                <th>商品名称</th>
                <th class="quantity">数量</th>
                <th class="price">单价（元）</th>
                <th class="price">小计（元）</th>
            </tr>
            </thead>
            <tbody>
            <c:choose>
                <c:when test="${not empty cartItems and cartItems.size() > 0}">
                    <c:forEach var="item" items="${cartItems}">
                        <tr>
                            <td class="product-name">${item.product.name}</td>
                            <td class="quantity">${item.quantity}</td>
                            <td class="price">¥<fmt:formatNumber value="${item.product.priceDouble}" pattern="#,##0.00"/></td>
                            <td class="price">¥<fmt:formatNumber value="${item.totalPrice}" pattern="#,##0.00"/></td>
                        </tr>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <tr>
                        <td colspan="4" style="text-align: center; padding: 20px;">购物车为空</td>
                    </tr>
                </c:otherwise>
            </c:choose>
            </tbody>
        </table>

        <%-- 总计金额 --%>
        <div class="total-section">
            订单总计：¥ <fmt:formatNumber value="${total}" pattern="#,##0.00"/>
        </div>

        <%-- 提交订单按钮 --%>
        <c:if test="${not empty cartItems and cartItems.size() > 0}">
            <button type="submit" class="btn-submit">提交订单</button>
        </c:if>

        <%-- 返回链接 --%>
        <c:choose>
            <c:when test="${isBuyNow}">
                <a href="product?action=detail&id=${cartItems[0].productId}" class="back-link">← 返回商品详情</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/cart" class="back-link">← 返回购物车</a>
            </c:otherwise>
        </c:choose>
    </form>
</div>
</body>
</html>
