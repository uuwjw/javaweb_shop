<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="activeNav" value="dashboard" scope="request"/>
<c:set var="pageTitle" value="数据看板" scope="request"/>
<%@ include file="includes/header.jspf" %>

<div class="page-head">
    <div>
        <span class="eyebrow">Overview</span>
        <h1>数据看板</h1>
        <p class="page-desc">以下数据均来自商城数据库实时查询，用于快速了解商品、订单与用户概况。</p>
    </div>
    <div class="page-head-actions">
        <a class="btn btn-ghost" href="${ctx}/admin/products">商品管理</a>
        <a class="btn btn-primary" href="${ctx}/admin/orders">订单管理</a>
    </div>
</div>

<div class="stat-grid">
    <div class="stat-card">
        <div class="stat-label">商品总数</div>
        <div class="stat-value"><fmt:formatNumber value="${productCount}" pattern="#,##0"/></div>
        <div class="stat-hint">商城全部商品记录</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">用户总数</div>
        <div class="stat-value"><fmt:formatNumber value="${userCount}" pattern="#,##0"/></div>
        <div class="stat-hint">普通注册用户</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">订单总数</div>
        <div class="stat-value"><fmt:formatNumber value="${orderCount}" pattern="#,##0"/></div>
        <div class="stat-hint">包含全部订单状态</div>
    </div>
    <div class="stat-card accent">
        <div class="stat-label">累计销售额</div>
        <div class="stat-value">¥<fmt:formatNumber value="${totalSales}" pattern="#,##0.00"/></div>
        <div class="stat-hint">今日 ¥<fmt:formatNumber value="${todaySales}" pattern="#,##0.00"/>（不含已取消）</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">待付款订单</div>
        <div class="stat-value clay"><fmt:formatNumber value="${pendingCount}" pattern="#,##0"/></div>
        <div class="stat-hint"><a href="${ctx}/admin/orders?status=pending">查看待付款订单</a></div>
    </div>
    <div class="stat-card">
        <div class="stat-label">低库存商品</div>
        <div class="stat-value clay"><fmt:formatNumber value="${lowStockCount}" pattern="#,##0"/></div>
        <div class="stat-hint">库存低于 <c:out value="${lowStockThreshold}"/> 件</div>
    </div>
</div>

<div class="admin-card">
    <div class="card-head">
        <div>
            <h2>近 7 天销售趋势</h2>
            <div class="card-sub">按订单创建日期统计，已取消订单不计入</div>
        </div>
        <span class="mono">Last 7 Days</span>
    </div>
    <div class="card-body">
        <c:choose>
            <c:when test="${not trendHasData}">
                <div class="empty-state">
                    <div class="empty-title">暂无趋势数据</div>
                    <p>最近 7 天还没有有效订单。</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="trend-chart" role="img" aria-label="最近 7 天销售额柱状图">
                    <c:forEach var="item" items="${salesTrend}">
                        <div class="trend-item ${item.percent == 0 ? 'zero' : ''}">
                            <div class="trend-bar-wrap">
                                <div class="trend-bar" style="height:${item.percent}%"></div>
                            </div>
                            <span class="trend-amount">¥<fmt:formatNumber value="${item.amount}" pattern="#,##0"/></span>
                            <span class="trend-label"><c:out value="${item.label}"/></span>
                            <span class="trend-count"><c:out value="${item.count}"/> 单</span>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<div class="dashboard-columns">
    <div class="admin-card">
        <div class="card-head">
            <div>
                <h2>最近订单</h2>
                <div class="card-sub">按下单时间倒序展示最近 8 条</div>
            </div>
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/orders">全部订单</a>
        </div>
        <div class="card-body flush">
            <c:choose>
                <c:when test="${empty recentOrders}">
                    <div class="empty-state">
                        <div class="empty-title">还没有订单</div>
                        <p>当用户提交订单后，这里会显示最新记录。</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-wrap">
                        <table class="admin-table">
                            <thead>
                            <tr>
                                <th>订单号</th>
                                <th>用户</th>
                                <th>金额</th>
                                <th>状态</th>
                                <th>下单时间</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach var="order" items="${recentOrders}">
                                <tr>
                                    <td class="cell-mono">
                                        <a href="${ctx}/admin/orders?action=detail&amp;id=${order.id}">
                                            <c:out value="${order.orderNumber}"/>
                                        </a>
                                    </td>
                                    <td><c:out value="${empty order.username ? '未知用户' : order.username}"/></td>
                                    <td>¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${order.status == 'pending'}"><span class="status status-pending">待付款</span></c:when>
                                            <c:when test="${order.status == 'processing'}"><span class="status status-processing">待发货</span></c:when>
                                            <c:when test="${order.status == 'shipped'}"><span class="status status-shipped">已发货</span></c:when>
                                            <c:when test="${order.status == 'delivered'}"><span class="status status-delivered">已完成</span></c:when>
                                            <c:when test="${order.status == 'cancelled'}"><span class="status status-cancelled">已取消</span></c:when>
                                            <c:otherwise><span class="status status-default"><c:out value="${order.status}"/></span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="cell-muted"><fmt:formatDate value="${order.createdAt}" pattern="yyyy-MM-dd HH:mm"/></td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <div class="admin-card">
        <div class="card-head">
            <div>
                <h2>低库存商品</h2>
                <div class="card-sub">库存低于 <c:out value="${lowStockThreshold}"/> 件</div>
            </div>
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/products?sort=stock_asc">库存排序</a>
        </div>
        <c:choose>
            <c:when test="${empty lowStockProducts}">
                <div class="empty-state">
                    <div class="empty-title">库存状态良好</div>
                    <p>暂无低于阈值的商品。</p>
                </div>
            </c:when>
            <c:otherwise>
                <ul class="low-stock-list">
                    <c:forEach var="product" items="${lowStockProducts}">
                        <li>
                            <img class="product-thumb" src="${ctx}/images/${product.safeImageUrl}"
                                 alt="${fn:escapeXml(product.name)}">
                            <div class="item-main">
                                <div class="item-name"><c:out value="${product.name}"/></div>
                                <div class="item-meta"><c:out value="${product.category}"/></div>
                            </div>
                            <span class="stock-number">余 <c:out value="${product.stock}"/></span>
                            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/products?action=form&amp;id=${product.id}">编辑</a>
                        </li>
                    </c:forEach>
                </ul>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<%@ include file="includes/footer.jspf" %>
