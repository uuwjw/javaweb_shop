package com.shopping.controller;

import com.shopping.dao.ProductDAO;
import com.shopping.model.Product;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/product")
public class ProductServlet extends HttpServlet {
    private ProductDAO productDAO;
    
    @Override
    public void init() {
        productDAO = new ProductDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 全局解决中文参数乱码（必须放在最前面）
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        String action = request.getParameter("action");
        
        if (action == null) {
            action = "list";
        }
        
        switch (action) {
            case "list":
                listProducts(request, response);
                break;
            case "detail":
                showProductDetail(request, response);
                break;
            case "search":
                // 搜索功能复用list的筛选逻辑，避免重复代码
                searchProducts(request, response);
                break;
            case "category":
                // 分类功能复用list的筛选逻辑
                listProductsByCategory(request, response);
                break;
            default:
                listProducts(request, response);
                break;
        }
    }
    
    private void listProducts(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. 获取并清洗参数（和index.jsp逻辑完全对齐）
        String searchKeyword = request.getParameter("keyword");
        String category = request.getParameter("category");
        
        // 清洗关键词：空值/纯空格置为null
        if (searchKeyword != null) {
            searchKeyword = searchKeyword.trim();
            if (searchKeyword.isEmpty()) {
                searchKeyword = null;
            }
        }
        
        // 清洗分类：空值/纯空格置为null
        if (category != null) {
            category = category.trim();
            if (category.isEmpty()) {
                category = null;
            }
        }
        
        // 2. 组合筛选逻辑（优先级：分类+关键词 > 仅关键词 > 仅分类 > 全部商品）
        List<Product> products;
        if (searchKeyword != null && category != null) {
            // 分类+关键词组合筛选
            products = productDAO.searchProductsByCategory(category, searchKeyword);
        } else if (searchKeyword != null) {
            // 仅关键词搜索
            products = productDAO.searchProducts(searchKeyword);
        } else if (category != null) {
            // 仅分类筛选
            products = productDAO.getProductsByCategory(category);
        } else {
            // 无筛选：全部商品
            products = productDAO.getAllProducts();
        }
        
        // 3. 存入request域（供product-list.jsp使用）
        request.setAttribute("products", products);
        request.setAttribute("searchKeyword", searchKeyword); // 回显搜索关键词
        request.setAttribute("category", category); // 回显选中的分类
        
        // 4. 转发到商品列表页
        request.getRequestDispatcher("/product-list.jsp").forward(request, response);
    }
    
    private void showProductDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Product product = productDAO.getProductById(id);
            
            if (product != null) {
                request.setAttribute("product", product);
                request.getRequestDispatcher("/product-detail.jsp").forward(request, response);
            } else {
                request.setAttribute("errorMessage", "商品不存在");
                request.getRequestDispatcher("/error.jsp").forward(request, response);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "无效的商品ID");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }
    
    
    private void searchProducts(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 直接调用list方法，自动处理keyword参数
        listProducts(request, response);
    }
    
   
    private void listProductsByCategory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 直接调用list方法，自动处理category参数
        listProducts(request, response);
    }
}
