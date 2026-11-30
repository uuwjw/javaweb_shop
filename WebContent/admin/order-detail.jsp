<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="activeNav" value="orders" scope="request"/>
<c:set var="pageTitle" value="订单详情" scope="request"/>
<%@ include file="includes/header.jspf" %>

<div class="page-head">
    <div>
        <span class="eyebrow">Orders / Detail</span>
        <h1>订单详情</h1>
        <p class="page-desc">订单号 <span class="cell-mono"><c:out value="${order.orderNumber}"/></span></p>
    </div>
    <div class="page-head-actions">
        <a class="btn btn-ghost" href="${ctx}/admin/orders">返回订单列表</a>
    </div>
</div>

<div class="admin-card">
    <div class="card-head">
        <div>
            <h2>订单信息</h2>
            <div class="card-sub">下单时间 <fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm:ss"/></div>
        </div>
        <span class="status ${order.statusCssClass}"><c:out value="${order.adminStatusText}"/></span>
    </div>
    <div class="card-body">
        <div class="detail-grid">
            <div class="detail-item">
                <div class="detail-label">订单号</div>
                <div class="detail-value cell-mono"><c:out value="${order.orderNumber}"/></div>
            </div>
            <div class="detail-item">
                <div class="detail-label">下单用户</div>
                <div class="detail-value">
                    <c:choose>
                        <c:when test="${not empty orderUser}">
                            <a href="${ctx}/admin/users?id=${orderUser.id}"><c:out value="${orderUser.username}"/></a>
                        </c:when>
                        <c:otherwise>未知用户（ID: <c:out value="${order.userId}"/>）</c:otherwise>
                    </c:choose>
                </div>
            </div>
            <div class="detail-item">
                <div class="detail-label">支付方式</div>
                <div class="detail-value"><c:out value="${order.paymentMethodText}"/></div>
            </div>
            <div class="detail-item">
                <div class="detail-label">更新时间</div>
                <div class="detail-value"><fmt:formatDate value="${order.updatedAt}" pattern="yyyy-MM-dd HH:mm:ss"/></div>
            </div>
            <div class="detail-item">
                <div class="detail-label">收货地址</div>
                <div class="detail-value"><c:out value="${empty order.shippingAddress ? '未填写' : order.shippingAddress}"/></div>
            </div>
            <div class="detail-item">
                <div class="detail-label">用户账号 / 联系邮箱</div>
                <div class="detail-value">
                    <c:choose>
                        <c:when test="${not empty orderUser}">
                            <c:out value="${orderUser.username}"/> · <c:out value="${orderUser.email}"/>
                        </c:when>
                        <c:otherwise>—</c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="admin-card">
    <div class="card-head">
        <div>
            <h2>商品明细</h2>
            <div class="card-sub">共 <c:out value="${fn:length(orderItems)}"/> 项，金额为下单时记录值，不随商品改价变化。</div>
        </div>
    </div>
    <div class="card-body flush">
        <c:choose>
            <c:when test="${empty orderItems}">
                <div class="empty-state">
                    <div class="empty-title">暂无商品明细</div>
                    <p>该订单可能没有关联的订单项。</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                    <table class="admin-table">
                        <thead>
                        <tr>
                            <th>商品名称</th>
                            <th>商品 ID</th>
                            <th>单价</th>
                            <th>数量</th>
                            <th>小计</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="item" items="${orderItems}">
                            <tr>
                                <td class="cell-strong"><c:out value="${empty item.productName ? '商品已删除' : item.productName}"/></td>
                                <td class="cell-mono"><c:out value="${item.productId}"/></td>
                                <td>¥<fmt:formatNumber value="${item.price}" pattern="#,##0.00"/></td>
                                <td><c:out value="${item.quantity}"/></td>
                                <td>¥<fmt:formatNumber value="${item.totalPrice}" pattern="#,##0.00"/></td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
    <div class="detail-total">
        <span class="total-label">订单总额</span>
        <span class="total-value">¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/></span>
    </div>
</div>

<div class="admin-card">
    <div class="card-head">
        <div>
            <h2>订单状态</h2>
            <div class="card-sub">状态流转需符合业务规则：已取消、已完成的订单不可再变更。</div>
        </div>
    </div>
    <div class="card-body">
        <c:choose>
            <c:when test="${empty nextStatuses}">
                <div class="admin-alert info">
                    <span class="alert-dot"></span>
                    <span>当前状态为“<c:out value="${order.adminStatusText}"/>”，已是终态，无需继续操作。</span>
                </div>
            </c:when>
            <c:otherwise>
                <form class="status-form" action="${ctx}/admin/orders" method="post"
                      data-confirm="确定要更新该订单状态吗？">
                    <input type="hidden" name="action" value="updateStatus">
                    <input type="hidden" name="id" value="${order.id}">
                    <div class="filter-field">
                        <label class="filter-label" for="statusSelect">变更为</label>
                        <select id="statusSelect" name="status" required>
                            <c:forEach var="next" items="${nextStatuses}">
                                <option value="${next.value}"><c:out value="${next.text}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-primary">更新状态</button>
                </form>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<%@ include file="includes/footer.jspf" %>
