package com.shopping.controller;

import com.shopping.dao.ProductDAO;
import com.shopping.model.Product;
import com.shopping.util.AdminAuthUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

/**
 * 管理员商品管理：列表、新增、编辑、删除、下架、图片上传。
 * 所有写操作使用 POST，成功后重定向（PRG），避免刷新重复提交。
 */
@WebServlet("/admin/products")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class AdminProductServlet extends HttpServlet {

    private static final int PAGE_SIZE = 12;
    private static final long MAX_IMAGE_SIZE = 5 * 1024 * 1024L;

    private ProductDAO productDAO;

    @Override
    public void init() {
        productDAO = new ProductDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        if (!ensureAdmin(request, response)) {
            return;
        }

        String action = request.getParameter("action");
        if ("form".equals(action)) {
            showForm(request, response);
        } else {
            listProducts(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        if (!ensureAdmin(request, response)) {
            return;
        }

        try {
            String action = request.getParameter("action");
            if ("save".equals(action)) {
                saveProduct(request, response);
            } else if ("delete".equals(action)) {
                deleteProduct(request, response);
            } else if ("offline".equals(action)) {
                offlineProduct(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/products");
            }
        } catch (IllegalStateException e) {
            // 上传文件超过 @MultipartConfig 限制时，Tomcat 在解析参数阶段抛出该异常
            request.setAttribute("errorMessage", "上传文件过大，单张图片不能超过 5MB。");
            request.setAttribute("categories", productDAO.getAllCategories());
            request.getRequestDispatcher("/admin/product-form.jsp").forward(request, response);
        }
    }

    // ---------------- 列表 ----------------

    private void listProducts(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = clean(request.getParameter("keyword"));
        String category = clean(request.getParameter("category"));
        String sort = clean(request.getParameter("sort"));
        int page = AdminAuthUtil.parsePage(request.getParameter("page"));

        int total = productDAO.countProductsForAdmin(keyword, category);
        int totalPages = total == 0 ? 1 : (int) Math.ceil(total / (double) PAGE_SIZE);
        if (page > totalPages) {
            page = totalPages;
        }

        List<Product> products = productDAO.searchProductsForAdmin(
                keyword, category, sort, (page - 1) * PAGE_SIZE, PAGE_SIZE);

        request.setAttribute("products", products);
        request.setAttribute("categories", productDAO.getAllCategories());
        request.setAttribute("keyword", keyword);
        request.setAttribute("category", category);
        request.setAttribute("sort", sort);
        request.setAttribute("page", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("total", total);

        request.getRequestDispatcher("/admin/products.jsp").forward(request, response);
    }

    // ---------------- 新增 / 编辑表单 ----------------

    private void showForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = AdminAuthUtil.parsePositiveInt(request.getParameter("id"));
        Product product = null;
        if (id > 0) {
            product = productDAO.getProductById(id);
            if (product == null) {
                request.getSession().setAttribute("adminFlashError", "商品不存在或已被删除");
                response.sendRedirect(request.getContextPath() + "/admin/products");
                return;
            }
        }
        forwardForm(request, response, product, null);
    }

    // ---------------- 保存 ----------------

    private void saveProduct(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = AdminAuthUtil.parsePositiveInt(request.getParameter("id"));
        String name = clean(request.getParameter("name"));
        String description = clean(request.getParameter("description"));
        String category = clean(request.getParameter("category"));
        String priceText = clean(request.getParameter("price"));
        String stockText = clean(request.getParameter("stock"));

        Product existing = null;
        if (id > 0) {
            existing = productDAO.getProductById(id);
            if (existing == null) {
                request.getSession().setAttribute("adminFlashError", "商品不存在或已被删除");
                response.sendRedirect(request.getContextPath() + "/admin/products");
                return;
            }
        }

        Product formProduct = new Product();
        formProduct.setId(id > 0 ? id : 0);
        formProduct.setName(name);
        formProduct.setDescription(description);
        formProduct.setCategory(category);
        if (existing != null) {
            formProduct.setImageUrl(existing.getImageUrl());
            formProduct.setCreatedAt(existing.getCreatedAt());
        }

        StringBuilder error = new StringBuilder();

        if (name == null || name.isEmpty()) {
            error.append("商品名称不能为空。");
        } else if (name.length() > 200) {
            error.append("商品名称不能超过 200 个字符。");
        }
        if (category == null || category.isEmpty()) {
            error.append("请填写商品分类。");
        } else if (category.length() > 50) {
            error.append("商品分类不能超过 50 个字符。");
        }

        BigDecimal price = null;
        if (priceText == null || priceText.isEmpty()) {
            error.append("请填写商品价格。");
        } else {
            try {
                price = new BigDecimal(priceText);
                if (price.compareTo(BigDecimal.ZERO) < 0) {
                    error.append("商品价格不能小于 0。");
                }
            } catch (NumberFormatException e) {
                error.append("商品价格格式不正确。");
            }
        }
        formProduct.setPrice(price == null ? BigDecimal.ZERO : price);

        int stock = -1;
        if (stockText == null || stockText.isEmpty()) {
            error.append("请填写商品库存。");
        } else {
            try {
                stock = Integer.parseInt(stockText);
                if (stock < 0) {
                    error.append("商品库存不能小于 0。");
                }
            } catch (NumberFormatException e) {
                error.append("商品库存必须为整数。");
            }
        }
        formProduct.setStock(stock < 0 ? 0 : stock);

        // 处理图片上传（失败时保留原图）
        String imageUrl = existing == null ? null : existing.getImageUrl();
        String contentType = request.getContentType();
        boolean multipart = contentType != null
                && contentType.toLowerCase().startsWith("multipart/");
        if (multipart) {
            try {
                Part imagePart = request.getPart("image");
                if (imagePart != null && imagePart.getSize() > 0
                        && imagePart.getSubmittedFileName() != null
                        && !imagePart.getSubmittedFileName().trim().isEmpty()) {
                    if (imagePart.getSize() > MAX_IMAGE_SIZE) {
                        error.append("图片大小不能超过 5MB。");
                    } else {
                        String uploaded = saveImage(imagePart);
                        if (uploaded == null) {
                            error.append("图片格式仅支持 jpg、jpeg、png、webp。");
                        } else {
                            imageUrl = uploaded;
                        }
                    }
                }
            } catch (IllegalStateException e) {
                error.append("上传图片过大，请选择 5MB 以内的图片。");
            } catch (IOException e) {
                error.append("图片保存失败，请稍后重试。");
            } catch (ServletException e) {
                error.append("图片上传请求无效，请重新选择图片。");
            }
        }
        formProduct.setImageUrl(imageUrl);

        if (error.length() > 0) {
            forwardForm(request, response, formProduct, error.toString());
            return;
        }

        boolean success;
        if (id > 0) {
            success = productDAO.updateProduct(formProduct);
        } else {
            success = productDAO.addProduct(formProduct);
        }

        if (success) {
            request.getSession().setAttribute("adminFlashSuccess",
                    id > 0 ? "商品已更新" : "商品已新增");
            response.sendRedirect(request.getContextPath() + "/admin/products");
        } else {
            forwardForm(request, response, formProduct, "商品保存失败，请检查数据后重试。");
        }
    }

    /**
     * 保存图片到 WebContent/images，返回仅包含文件名的相对路径。
     * 文件名使用 UUID，避免覆盖已有图片。
     */
    private String saveImage(Part part) throws IOException {
        String submitted = part.getSubmittedFileName();
        String ext = getExtension(submitted);
        if (ext == null) {
            return null;
        }
        String fileName = UUID.randomUUID().toString().replace("-", "") + "." + ext;

        String imagesPath = getServletContext().getRealPath("/images");
        if (imagesPath == null) {
            return null;
        }
        File dir = new File(imagesPath);
        if (!dir.exists() && !dir.mkdirs()) {
            return null;
        }
        File target = new File(dir, fileName);
        if (!target.getCanonicalPath().startsWith(dir.getCanonicalPath())) {
            return null;
        }
        part.write(target.getAbsolutePath());
        return fileName;
    }

    private String getExtension(String fileName) {
        if (fileName == null) {
            return null;
        }
        int dot = fileName.lastIndexOf('.');
        if (dot < 0 || dot == fileName.length() - 1) {
            return null;
        }
        String ext = fileName.substring(dot + 1).toLowerCase();
        if ("jpg".equals(ext) || "jpeg".equals(ext) || "png".equals(ext) || "webp".equals(ext)) {
            return ext;
        }
        return null;
    }

    private void forwardForm(HttpServletRequest request, HttpServletResponse response,
                             Product product, String error) throws ServletException, IOException {
        request.setAttribute("product", product);
        request.setAttribute("isEdit", product != null && product.getId() > 0);
        request.setAttribute("categories", productDAO.getAllCategories());
        if (error != null) {
            request.setAttribute("errorMessage", error);
        }
        request.getRequestDispatcher("/admin/product-form.jsp").forward(request, response);
    }

    // ---------------- 删除 / 下架 ----------------

    private void deleteProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int id = AdminAuthUtil.parsePositiveInt(request.getParameter("id"));
        if (id <= 0) {
            request.getSession().setAttribute("adminFlashError", "无效的商品 ID");
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        int references = productDAO.countProductReferences(id);
        if (references > 0) {
            // 已被订单或购物车引用，禁止物理删除，避免订单详情无法显示
            request.getSession().setAttribute("adminFlashError",
                    "该商品已被订单或购物车引用，不能直接删除。可执行“下架”（库存置 0）。");
        } else if (productDAO.deleteProduct(id)) {
            request.getSession().setAttribute("adminFlashSuccess", "商品已删除");
        } else {
            request.getSession().setAttribute("adminFlashError", "商品删除失败，请稍后重试");
        }
        response.sendRedirect(request.getContextPath() + "/admin/products");
    }

    private void offlineProduct(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int id = AdminAuthUtil.parsePositiveInt(request.getParameter("id"));
        if (id <= 0) {
            request.getSession().setAttribute("adminFlashError", "无效的商品 ID");
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        Product product = productDAO.getProductById(id);
        if (product == null) {
            request.getSession().setAttribute("adminFlashError", "商品不存在");
        } else if (product.getStock() == 0) {
            request.getSession().setAttribute("adminFlashError", "该商品已是下架状态（库存为 0）");
        } else {
            product.setStock(0);
            if (productDAO.updateProduct(product)) {
                request.getSession().setAttribute("adminFlashSuccess", "商品已下架（库存置 0）");
            } else {
                request.getSession().setAttribute("adminFlashError", "商品下架失败，请稍后重试");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/products");
    }

    // ---------------- 通用 ----------------

    private boolean ensureAdmin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (!AdminAuthUtil.isAdmin(session)) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return false;
        }
        return true;
    }

    private String clean(String value) {
        return value == null ? null : value.trim();
    }
}
