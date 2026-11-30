package com.shopping.controller;

import com.shopping.dao.ProductDAO;
import com.shopping.model.Product;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.Arrays;
import java.util.List;

@WebServlet("/testProductDAO")
public class TestProductDAO extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html>");
        out.println("<html><head><title>ProductDAO测试</title></head><body>");
        out.println("<h1>ProductDAO测试结果</h1>");
        
        try {
            ProductDAO productDAO = new ProductDAO();
            
            // 测试获取特定ID的产品
            out.println("<h2>检查指定产品是否存在：</h2>");
            List<Integer> testIds = Arrays.asList(26, 27, 28, 29, 30);
            
            for (int id : testIds) {
                Product product = productDAO.getProductById(id);
                if (product != null) {
                    out.println("<p style='color:green'>产品 ID " + id + " 已成功添加 - 名称: " + product.getName() + "</p>");
                } else {
                    out.println("<p style='color:red'>产品 ID " + id + " 未找到，请检查是否已正确插入</p>");
                }
            }
            
            // 显示最近添加的几个产品
            out.println("<h2>最近添加的产品：</h2>");
            List<Product> recentProducts = productDAO.getAllProducts().subList(0, Math.min(5, productDAO.getAllProducts().size()));
            out.println("<table border='1' style='border-collapse: collapse;'>");
            out.println("<tr><th>ID</th><th>名称</th><th>价格</th><th>库存</th><th>分类</th></tr>");
            
            for (Product product : recentProducts) {
                out.println("<tr>");
                out.println("<td>" + product.getId() + "</td>");
                out.println("<td>" + product.getName() + "</td>");
                out.println("<td>" + product.getPrice() + "</td>");
                out.println("<td>" + product.getStock() + "</td>");
                out.println("<td>" + product.getCategory() + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            
        } catch (Exception e) {
            out.println("<p style='color:red'>发生错误: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
        
        out.println("</body></html>");
    }
}