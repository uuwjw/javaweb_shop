<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="activeNav" value="users" scope="request"/>
<c:set var="pageTitle" value="用户管理" scope="request"/>
<%@ include file="includes/header.jspf" %>

<div class="page-head">
    <div>
        <span class="eyebrow">Users</span>
        <h1>用户管理</h1>
        <p class="page-desc">共 <strong><c:out value="${total}"/></strong> 个账号。支持按用户名、邮箱、手机号搜索，后台不展示用户密码。</p>
    </div>
</div>

<c:if test="${not empty detailError}">
    <div class="admin-alert error">
        <span class="alert-dot"></span>
        <span><c:out value="${detailError}"/></span>
    </div>
</c:if>

<c:if test="${not empty detailUser}">
    <div class="admin-card user-detail-panel">
        <div class="card-head">
            <div>
                <h2>用户详情</h2>
                <div class="card-sub">账号 ID：<c:out value="${detailUser.id}"/></div>
            </div>
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/users">关闭详情</a>
        </div>
        <div class="card-body">
            <div class="detail-grid">
                <div class="detail-item">
                    <div class="detail-label">用户名</div>
                    <div class="detail-value cell-strong"><c:out value="${detailUser.username}"/></div>
                </div>
                <div class="detail-item">
                    <div class="detail-label">角色</div>
                    <div class="detail-value">
                        <span class="role-badge ${detailUser.admin ? 'admin' : ''}">
                            <c:out value="${detailUser.admin ? 'ADMIN' : 'USER'}"/>
                        </span>
                    </div>
                </div>
                <div class="detail-item">
                    <div class="detail-label">邮箱</div>
                    <div class="detail-value"><c:out value="${empty detailUser.email ? '未填写' : detailUser.email}"/></div>
                </div>
                <div class="detail-item">
                    <div class="detail-label">手机号</div>
                    <div class="detail-value"><c:out value="${empty detailUser.phone ? '未填写' : detailUser.phone}"/></div>
                </div>
                <div class="detail-item">
                    <div class="detail-label">注册时间</div>
                    <div class="detail-value"><fmt:formatDate value="${detailUser.createdAt}" pattern="yyyy-MM-dd HH:mm:ss"/></div>
                </div>
                <div class="detail-item">
                    <div class="detail-label">收货地址</div>
                    <div class="detail-value"><c:out value="${empty detailUser.address ? '暂无收货地址' : detailUser.address}"/></div>
                </div>
                <div class="detail-item">
                    <div class="detail-label">订单数量</div>
                    <div class="detail-value"><c:out value="${userOrderCount}"/> 笔</div>
                </div>
                <div class="detail-item">
                    <div class="detail-label">累计消费（不含已取消）</div>
                    <div class="detail-value">¥<fmt:formatNumber value="${userTotalSpent}" pattern="#,##0.00"/></div>
                </div>
            </div>
        </div>
    </div>
</c:if>

<div class="admin-card">
    <form class="filter-bar" action="${ctx}/admin/users" method="get">
        <div class="filter-field grow">
            <label class="filter-label" for="keyword">搜索用户</label>
            <input type="search" id="keyword" name="keyword" placeholder="用户名 / 邮箱 / 手机号"
                   value="${fn:escapeXml(keyword)}">
        </div>
        <button type="submit" class="btn btn-primary">搜索</button>
        <a class="btn btn-ghost" href="${ctx}/admin/users">重置</a>
    </form>

    <div class="table-wrap">
        <table class="admin-table">
            <thead>
            <tr>
                <th>ID</th>
                <th>用户名</th>
                <th>邮箱</th>
                <th>手机号</th>
                <th>注册时间</th>
                <th>角色</th>
                <th>操作</th>
            </tr>
            </thead>
            <tbody>
            <c:choose>
                <c:when test="${empty users}">
                    <tr>
                        <td colspan="7">
                            <div class="empty-state">
                                <div class="empty-title">没有找到用户</div>
                                <p>尝试更换关键词后再搜索。</p>
                            </div>
                        </td>
                    </tr>
                </c:when>
                <c:otherwise>
                    <c:forEach var="u" items="${users}">
                        <tr>
                            <td class="cell-mono"><c:out value="${u.id}"/></td>
                            <td class="cell-strong"><c:out value="${u.username}"/></td>
                            <td><c:out value="${empty u.email ? '—' : u.email}"/></td>
                            <td><c:out value="${empty u.phone ? '—' : u.phone}"/></td>
                            <td class="cell-muted"><fmt:formatDate value="${u.createdAt}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td>
                                <span class="role-badge ${u.admin ? 'admin' : ''}">
                                    <c:out value="${u.admin ? 'ADMIN' : 'USER'}"/>
                                </span>
                            </td>
                            <td>
                                <div class="cell-actions">
                                    <a class="btn btn-ghost btn-sm" href="${ctx}/admin/users?id=${u.id}">查看详情</a>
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
            <span class="pagination-info">第 <c:out value="${page}"/> / <c:out value="${totalPages}"/> 页，共 <c:out value="${total}"/> 个账号</span>
            <div class="pagination-links">
                <c:url var="prevUrl" value="/admin/users">
                    <c:param name="keyword" value="${keyword}"/>
                    <c:param name="page" value="${page - 1}"/>
                </c:url>
                <a class="page-link ${page <= 1 ? 'disabled' : ''}" href="${prevUrl}">上一页</a>

                <c:forEach var="p" begin="1" end="${totalPages}">
                    <c:url var="pageUrl" value="/admin/users">
                        <c:param name="keyword" value="${keyword}"/>
                        <c:param name="page" value="${p}"/>
                    </c:url>
                    <a class="page-link ${p == page ? 'active' : ''}" href="${pageUrl}"><c:out value="${p}"/></a>
                </c:forEach>

                <c:url var="nextUrl" value="/admin/users">
                    <c:param name="keyword" value="${keyword}"/>
                    <c:param name="page" value="${page + 1}"/>
                </c:url>
                <a class="page-link ${page >= totalPages ? 'disabled' : ''}" href="${nextUrl}">下一页</a>
            </div>
        </div>
    </c:if>
</div>

<%@ include file="includes/footer.jspf" %>
