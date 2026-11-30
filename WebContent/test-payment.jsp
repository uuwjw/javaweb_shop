<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>支付测试页面</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            background-color: #f5f5f5;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            background-color: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .status-badge {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: bold;
        }
        .status-pending {
            background-color: #fff3cd;
            color: #856404;
        }
        .status-processing {
            background-color: #d1ecf1;
            color: #0c5460;
        }
        .status-shipped {
            background-color: #cce5ff;
            color: #004085;
        }
        .status-delivered {
            background-color: #d4edda;
            color: #155724;
        }
        .status-cancelled {
            background-color: #f8d7da;
            color: #721c24;
        }
        .btn {
            display: inline-block;
            padding: 8px 16px;
            background-color: #007bff;
            color: white;
            text-decoration: none;
            border-radius: 4px;
            border: none;
            cursor: pointer;
        }
        .btn:hover {
            background-color: #0056b3;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>支付测试页面</h1>
        
        <c:if test="${not empty param.message}">
            <div style="background-color: #d4edda; color: #155724; padding: 10px; border-radius: 4px; margin-bottom: 20px;">
                ${param.message}
            </div>
        </c:if>
        
        <c:if test="${not empty orders}">
            <h2>您的订单列表</h2>
            <c:forEach var="order" items="${orders}">
                <div style="border: 1px solid #ddd; padding: 15px; margin-bottom: 15px; border-radius: 4px;">
                    <div style="display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <strong>订单号:</strong> ${order.orderNumber}<br>
                            <strong>创建时间:</strong> <fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm:ss" /><br>
                            <strong>总金额:</strong> ¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/>
                        </div>
                        <span class="status-badge status-${order.status}">
                            ${order.statusText}
                        </span>
                    </div>
                    
                    <c:if test="${order.status eq 'pending'}">
                        <div style="margin-top: 15px;">
                            <a href="order?action=pay&id=${order.id}" class="btn">去支付</a>
                        </div>
                    </c:if>
                    
                    <div style="margin-top: 10px;">
                        <a href="order?action=detail&id=${order.id}" class="btn" style="background-color: #6c757d;">查看详情</a>
                    </div>
                </div>
            </c:forEach>
        </c:if>
        
        <c:if test="${empty orders}">
            <p>暂无订单。</p>
        </c:if>
        
        <div style="margin-top: 20px;">
            <a href="index.jsp" class="btn" style="background-color: #28a745;">返回首页</a>
        </div>
    </div>
    
    <script>
        // 检查URL参数中是否有支付成功的标记
        window.onload = function() {
            const urlParams = new URLSearchParams(window.location.search);
            const paymentSuccess = urlParams.get('paymentSuccess');
            
            if (paymentSuccess === 'true') {
                alert('支付成功！');
                
                // 从URL中移除参数
                const newUrl = window.location.pathname;
                history.replaceState({}, document.title, newUrl);
            }
        };
    </script>
</body>
</html>