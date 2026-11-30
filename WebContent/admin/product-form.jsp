<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="activeNav" value="products" scope="request"/>
<c:set var="pageTitle" value="${isEdit ? '编辑商品' : '新增商品'}" scope="request"/>
<%@ include file="includes/header.jspf" %>

<div class="page-head">
    <div>
        <span class="eyebrow">Products / Form</span>
        <h1><c:out value="${isEdit ? '编辑商品' : '新增商品'}"/></h1>
        <p class="page-desc">
            <c:choose>
                <c:when test="${isEdit}">修改商品信息；不选择新图片时保留原图片。</c:when>
                <c:otherwise>填写商品信息并上传图片，保存后立即出现在商品列表中。</c:otherwise>
            </c:choose>
        </p>
    </div>
    <div class="page-head-actions">
        <a class="btn btn-ghost" href="${ctx}/admin/products">返回商品列表</a>
    </div>
</div>

<c:if test="${not empty errorMessage}">
    <div class="admin-alert error">
        <span class="alert-dot"></span>
        <span><c:out value="${errorMessage}"/></span>
    </div>
</c:if>

<div class="admin-card">
    <div class="card-head">
        <div>
            <h2>商品信息</h2>
            <div class="card-sub">带 <span class="required">*</span> 的字段为必填项</div>
        </div>
        <span class="mono">${isEdit ? 'Edit Mode' : 'Create Mode'}</span>
    </div>
    <div class="card-body">
        <form class="admin-form" action="${ctx}/admin/products" method="post"
              enctype="multipart/form-data" autocomplete="off">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="${empty product ? 0 : product.id}">

            <div class="form-field full">
                <label for="name">商品名称 <span class="required">*</span></label>
                <input type="text" id="name" name="name" maxlength="200" required
                       placeholder="例如：小米 Redmi Book Pro 16 轻薄笔记本"
                       value="${fn:escapeXml(product.name)}">
            </div>

            <div class="form-field">
                <label for="category">商品分类 <span class="required">*</span></label>
                <input type="text" id="category" name="category" maxlength="50" required
                       list="categoryOptions" placeholder="选择或输入分类"
                       value="${fn:escapeXml(product.category)}">
                <datalist id="categoryOptions">
                    <c:forEach var="cat" items="${categories}">
                        <option value="${fn:escapeXml(cat)}"></option>
                    </c:forEach>
                </datalist>
                <span class="field-hint">可直接输入新分类，保存后会自动出现在筛选列表中。</span>
            </div>

            <div class="form-field">
                <label for="price">价格（元）<span class="required">*</span></label>
                <input type="number" id="price" name="price" min="0" step="0.01" required
                       placeholder="0.00" value="${empty product ? '' : product.price}">
                <span class="field-hint">价格不能小于 0，最多保留两位小数。</span>
            </div>

            <div class="form-field">
                <label for="stock">库存（件）<span class="required">*</span></label>
                <input type="number" id="stock" name="stock" min="0" step="1" required
                       placeholder="0" value="${empty product ? '' : product.stock}">
                <span class="field-hint">库存为 0 时前台显示缺货，可视为下架状态。</span>
            </div>

            <div class="form-field">
                <label for="image">商品图片</label>
                <input type="file" id="image" name="image" accept=".jpg,.jpeg,.png,.webp"
                       data-preview="#imagePreview">
                <span class="field-hint">支持 jpg、jpeg、png、webp，大小不超过 5MB；不选择则保留原图。</span>
            </div>

            <div class="form-field full">
                <label for="description">商品描述</label>
                <textarea id="description" name="description"
                          placeholder="介绍商品材质、规格、适用场景等信息"><c:out value="${product.description}"/></textarea>
            </div>

            <div class="form-field full">
                <label>图片预览</label>
                <img id="imagePreview" class="image-preview" alt="商品图片预览"
                     src="${ctx}/images/${empty product ? 'shopping_cart.jpg' : product.safeImageUrl}">
                <c:if test="${isEdit}">
                    <span class="field-hint">当前图片：<c:out value="${empty product.imageUrl ? '未设置' : product.imageUrl}"/></span>
                </c:if>
            </div>

            <div class="form-actions">
                <button type="submit" class="btn btn-primary">${isEdit ? '保存修改' : '创建商品'}</button>
                <a class="btn btn-ghost" href="${ctx}/admin/products">取消</a>
            </div>
        </form>
    </div>
</div>

<%@ include file="includes/footer.jspf" %>
