<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="activeNav" value="products" scope="request"/>
<c:set var="pageTitle" value="商品管理" scope="request"/>
<%@ include file="includes/header.jspf" %>

<div class="page-head">
    <div>
        <span class="eyebrow">Products</span>
        <h1>商品管理</h1>
        <p class="page-desc">共 <strong><c:out value="${total}"/></strong> 件商品。支持按名称/描述搜索、按分类筛选、按库存排序。</p>
    </div>
    <div class="page-head-actions">
        <a class="btn btn-primary" href="${ctx}/admin/products?action=form">新增商品</a>
    </div>
</div>

<div class="admin-card">
    <form class="filter-bar" action="${ctx}/admin/products" method="get">
        <div class="filter-field grow">
            <label class="filter-label" for="keyword">关键词</label>
            <input type="search" id="keyword" name="keyword" placeholder="搜索商品名称或描述"
                   value="${fn:escapeXml(keyword)}">
        </div>
        <div class="filter-field">
            <label class="filter-label" for="category">分类</label>
            <select id="category" name="category">
                <option value="">全部分类</option>
                <c:forEach var="cat" items="${categories}">
                    <option value="${fn:escapeXml(cat)}" ${category == cat ? 'selected' : ''}>
                        <c:out value="${cat}"/>
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="filter-field">
            <label class="filter-label" for="sort">排序</label>
            <select id="sort" name="sort">
                <option value="newest" ${sort == 'newest' || empty sort ? 'selected' : ''}>最新上架</option>
                <option value="stock_asc" ${sort == 'stock_asc' ? 'selected' : ''}>库存从少到多</option>
                <option value="stock_desc" ${sort == 'stock_desc' ? 'selected' : ''}>库存从多到少</option>
                <option value="price_asc" ${sort == 'price_asc' ? 'selected' : ''}>价格从低到高</option>
                <option value="price_desc" ${sort == 'price_desc' ? 'selected' : ''}>价格从高到低</option>
            </select>
        </div>
        <button type="submit" class="btn btn-primary">筛选</button>
        <a class="btn btn-ghost" href="${ctx}/admin/products">重置</a>
    </form>

    <div class="table-wrap">
        <table class="admin-table">
            <thead>
            <tr>
                <th>ID</th>
                <th>图片</th>
                <th>商品</th>
                <th>分类</th>
                <th>价格</th>
                <th>库存</th>
                <th>操作</th>
            </tr>
            </thead>
            <tbody>
            <c:choose>
                <c:when test="${empty products}">
                    <tr>
                        <td colspan="7">
                            <div class="empty-state">
                                <div class="empty-title">没有找到商品</div>
                                <p>尝试更换关键词或分类，或者新增一件商品。</p>
                            </div>
                        </td>
                    </tr>
                </c:when>
                <c:otherwise>
                    <c:forEach var="product" items="${products}">
                        <tr>
                            <td class="cell-mono"><c:out value="${product.id}"/></td>
                            <td>
                                <img class="product-thumb" src="${ctx}/images/${product.safeImageUrl}"
                                     alt="${fn:escapeXml(product.name)}">
                            </td>
                            <td>
                                <div class="product-name-cell">
                                    <div class="cell-strong"><c:out value="${product.name}"/></div>
                                    <div class="cell-muted clamp-2"><c:out value="${product.description}"/></div>
                                </div>
                            </td>
                            <td><c:out value="${product.category}"/></td>
                            <td>¥<fmt:formatNumber value="${product.price}" pattern="#,##0.00"/></td>
                            <td>
                                <c:choose>
                                    <c:when test="${product.stock == 0}">
                                        <span class="status status-cancelled">已下架 / 缺货</span>
                                    </c:when>
                                    <c:when test="${product.stock lt 10}">
                                        <span class="status status-pending">库存紧张 · <c:out value="${product.stock}"/></span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="status status-delivered"><c:out value="${product.stock}"/> 件</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <div class="cell-actions">
                                    <a class="btn btn-ghost btn-sm"
                                       href="${ctx}/admin/products?action=form&amp;id=${product.id}">编辑</a>
                                    <c:if test="${product.stock > 0}">
                                        <form action="${ctx}/admin/products" method="post"
                                              data-confirm="确定要下架该商品吗？下架后库存将置为 0。">
                                            <input type="hidden" name="action" value="offline">
                                            <input type="hidden" name="id" value="${product.id}">
                                            <button type="submit" class="btn btn-ghost btn-sm">下架</button>
                                        </form>
                                    </c:if>
                                    <form action="${ctx}/admin/products" method="post"
                                          data-confirm="确定要删除该商品吗？若商品已被订单引用将无法删除。">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${product.id}">
                                        <button type="submit" class="btn btn-danger btn-sm">删除</button>
                                    </form>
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
            <span class="pagination-info">第 <c:out value="${page}"/> / <c:out value="${totalPages}"/> 页，共 <c:out value="${total}"/> 件</span>
            <div class="pagination-links">
                <c:url var="prevUrl" value="/admin/products">
                    <c:param name="keyword" value="${keyword}"/>
                    <c:param name="category" value="${category}"/>
                    <c:param name="sort" value="${sort}"/>
                    <c:param name="page" value="${page - 1}"/>
                </c:url>
                <a class="page-link ${page <= 1 ? 'disabled' : ''}" href="${prevUrl}">上一页</a>

                <c:forEach var="p" begin="1" end="${totalPages}">
                    <c:url var="pageUrl" value="/admin/products">
                        <c:param name="keyword" value="${keyword}"/>
                        <c:param name="category" value="${category}"/>
                        <c:param name="sort" value="${sort}"/>
                        <c:param name="page" value="${p}"/>
                    </c:url>
                    <a class="page-link ${p == page ? 'active' : ''}" href="${pageUrl}"><c:out value="${p}"/></a>
                </c:forEach>

                <c:url var="nextUrl" value="/admin/products">
                    <c:param name="keyword" value="${keyword}"/>
                    <c:param name="category" value="${category}"/>
                    <c:param name="sort" value="${sort}"/>
                    <c:param name="page" value="${page + 1}"/>
                </c:url>
                <a class="page-link ${page >= totalPages ? 'disabled' : ''}" href="${nextUrl}">下一页</a>
            </div>
        </div>
    </c:if>
</div>

<%@ include file="includes/footer.jspf" %>
