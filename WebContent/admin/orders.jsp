<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="activeNav" value="orders" scope="request"/>
<c:set var="pageTitle" value="订单管理" scope="request"/>
<%@ include file="includes/header.jspf" %>

<div class="page-head">
    <div>
        <span class="eyebrow">Orders</span>
        <h1>订单管理</h1>
        <p class="page-desc">共 <strong><c:out value="${total}"/></strong> 笔订单。可按订单号、用户名、状态和日期范围筛选。</p>
    </div>
</div>

<div class="admin-card">
    <form class="filter-bar" action="${ctx}/admin/orders" method="get">
        <div class="filter-field">
            <label class="filter-label" for="orderNumber">订单号</label>
            <input type="search" id="orderNumber" name="orderNumber" placeholder="输入订单号"
                   value="${fn:escapeXml(orderNumber)}">
        </div>
        <div class="filter-field">
            <label class="filter-label" for="username">用户名</label>
            <input type="search" id="username" name="username" placeholder="输入下单用户名"
                   value="${fn:escapeXml(username)}">
        </div>
        <div class="filter-field">
            <label class="filter-label" for="status">订单状态</label>
            <select id="status" name="status">
                <option value="">全部状态</option>
                <option value="pending" ${status == 'pending' ? 'selected' : ''}>待付款</option>
                <option value="processing" ${status == 'processing' ? 'selected' : ''}>待发货</option>
                <option value="shipped" ${status == 'shipped' ? 'selected' : ''}>已发货</option>
                <option value="delivered" ${status == 'delivered' ? 'selected' : ''}>已完成</option>
                <option value="cancelled" ${status == 'cancelled' ? 'selected' : ''}>已取消</option>
            </select>
        </div>
        <div class="filter-field">
            <label class="filter-label" for="startDate">开始日期</label>
            <input type="date" id="startDate" name="startDate" value="${fn:escapeXml(startDate)}">
        </div>
        <div class="filter-field">
            <label class="filter-label" for="endDate">结束日期</label>
            <input type="date" id="endDate" name="endDate" value="${fn:escapeXml(endDate)}">
        </div>
        <button type="submit" class="btn btn-primary">筛选</button>
        <a class="btn btn-ghost" href="${ctx}/admin/orders">重置</a>
    </form>

    <div class="table-wrap">
        <table class="admin-table">
            <thead>
            <tr>
                <th>订单号</th>
                <th>用户</th>
                <th>金额</th>
                <th>状态</th>
                <th>下单时间</th>
                <th>操作</th>
            </tr>
            </thead>
            <tbody>
            <c:choose>
                <c:when test="${empty orders}">
                    <tr>
                        <td colspan="6">
                            <div class="empty-state">
                                <div class="empty-title">没有符合条件的订单</div>
                                <p>调整筛选条件后再试，或等待用户下单。</p>
                            </div>
                        </td>
                    </tr>
                </c:when>
                <c:otherwise>
                    <c:forEach var="order" items="${orders}">
                        <tr>
                            <td class="cell-mono">
                                <a href="${ctx}/admin/orders?action=detail&amp;id=${order.id}">
                                    <c:out value="${order.orderNumber}"/>
                                </a>
                            </td>
                            <td><c:out value="${empty order.username ? '未知用户' : order.username}"/></td>
                            <td>¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/></td>
                            <td><span class="status ${order.statusCssClass}"><c:out value="${order.adminStatusText}"/></span></td>
                            <td class="cell-muted"><fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td>
                                <div class="cell-actions">
                                    <a class="btn btn-ghost btn-sm"
                                       href="${ctx}/admin/orders?action=detail&amp;id=${order.id}">查看详情</a>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
            </tbody>
        </table>
    </div>

    <c:if test="${totalPages > 1}">
        <div class="pagination">
            <span class="pagination-info">第 <c:out value="${page}"/> / <c:out value="${totalPages}"/> 页，共 <c:out value="${total}"/> 笔</span>
            <div class="pagination-links">
                <c:url var="prevUrl" value="/admin/orders">
                    <c:param name="orderNumber" value="${orderNumber}"/>
                    <c:param name="username" value="${username}"/>
                    <c:param name="status" value="${status}"/>
                    <c:param name="startDate" value="${startDate}"/>
                    <c:param name="endDate" value="${endDate}"/>
                    <c:param name="page" value="${page - 1}"/>
                </c:url>
                <a class="page-link ${page <= 1 ? 'disabled' : ''}" href="${prevUrl}">上一页</a>

                <c:forEach var="p" begin="1" end="${totalPages}">
                    <c:url var="pageUrl" value="/admin/orders">
                        <c:param name="orderNumber" value="${orderNumber}"/>
                        <c:param name="username" value="${username}"/>
                        <c:param name="status" value="${status}"/>
                        <c:param name="startDate" value="${startDate}"/>
                        <c:param name="endDate" value="${endDate}"/>
                        <c:param name="page" value="${p}"/>
                    </c:url>
                    <a class="page-link ${p == page ? 'active' : ''}" href="${pageUrl}"><c:out value="${p}"/></a>
                </c:forEach>

                <c:url var="nextUrl" value="/admin/orders">
                    <c:param name="orderNumber" value="${orderNumber}"/>
                    <c:param name="username" value="${username}"/>
                    <c:param name="status" value="${status}"/>
                    <c:param name="startDate" value="${startDate}"/>
                    <c:param name="endDate" value="${endDate}"/>
                    <c:param name="page" value="${page + 1}"/>
                </c:url>
                <a class="page-link ${page >= totalPages ? 'disabled' : ''}" href="${nextUrl}">下一页</a>
            </div>
        </div>
    </c:if>
</div>

<%@ include file="includes/footer.jspf" %>
