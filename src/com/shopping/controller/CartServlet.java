package com.shopping.controller;

import com.shopping.dao.CartDAO;
import com.shopping.dao.ProductDAO;
import com.shopping.dao.UserDAO;
import com.shopping.model.CartItem;
import com.shopping.model.Product;
import com.shopping.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {
    private CartDAO cartDAO;
    private ProductDAO productDAO;

    @Override
    public void init() {
        cartDAO = new CartDAO();
        productDAO = new ProductDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 调用整合后的showCartPage方法处理购物车页面展示
        showCartPage(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            if ("add".equals(action)) {
                addToCart(request, response, userId);
            } else if ("update".equals(action)) {
                updateCartItem(request, response, userId);
            } else if ("remove".equals(action)) {
                removeCartItem(request, response, userId);
            } else if ("clear".equals(action)) {
                clearCart(request, response, userId);
            } else {
                // 默认分支调用showCartPage，确保传递数据
                showCartPage(request, response);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "参数错误");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    private void showCartPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            HttpSession session = request.getSession(false);

            if (session == null) {
                System.out.println("CartServlet: Session为空，重定向到登录页面");
                response.sendRedirect("login.jsp?redirect=cart");
                return;
            }

            Integer userId = (Integer) session.getAttribute("userId");
            System.out.println("CartServlet: 获取用户ID = " + userId);

            if (userId == null) {
                System.out.println("CartServlet: 用户ID为空，重定向到登录页面");
                response.sendRedirect("login.jsp?redirect=cart");
                return;
            }

            // ===================== 新增核心代码 =====================
            // 1. 初始化UserDAO
            UserDAO userDAO = new UserDAO();
            // 2. 查询当前用户信息（包含默认地址）
            User currentUser = userDAO.getUserById(userId);
            // 3. 将用户信息存入request，供cart.jsp读取
            request.setAttribute("currentUser", currentUser);
            // 4. 打印日志验证（必须加，排查问题）
            System.out.println("===== 用户地址查询日志 =====");
            if (currentUser != null) {
                System.out.println("用户ID: " + currentUser.getId());
                System.out.println("用户名: " + currentUser.getUsername());
                System.out.println("用户地址: " + currentUser.getAddress()); // 关键：看是否有值
            } else {
                System.out.println("警告：currentUser为null，未查询到用户信息！");
            }
            // ===================== 新增代码结束 =====================

            // 获取购物车商品（原有逻辑，仅保留一份）
            List<CartItem> cartItems = cartDAO.getCartItems(userId);
            System.out.println("CartServlet: 获取到 " + cartItems.size() + " 个购物车项");

            // 计算总价并关联商品信息
            double total = 0;

            // 详细打印每个购物车项的信息
            for (int i = 0; i < cartItems.size(); i++) {
                CartItem item = cartItems.get(i);
                System.out.println("CartServlet: 购物车项 " + i + " - ID: " + item.getId() +
                        ", 用户ID: " + item.getUserId() +
                        ", 商品ID: " + item.getProductId() +
                        ", 数量: " + item.getQuantity());

                // 获取商品信息
                Product product = productDAO.getProductById(item.getProductId());
                if (product != null) {
                    item.setProduct(product);
                    System.out.println("CartServlet: 商品信息 - 名称: " + product.getName() +
                            ", 价格: " + product.getPriceDouble());
                    // 仅商品存在时计算总价，避免空指针
                    total += item.getTotalPrice().doubleValue();
                } else {
                    System.out.println("CartServlet: 警告 - 商品ID " + item.getProductId() + " 不存在！");
                }
            }

            System.out.println("CartServlet: 计算总价 = " + total);

            // 将数据设置到request作用域
            request.setAttribute("cartItems", cartItems);
            request.setAttribute("total", total);

            // 转发到cart.jsp
            System.out.println("CartServlet: 转发到cart.jsp");
            request.getRequestDispatcher("/cart.jsp").forward(request, response);

        } catch (Exception e) {
            System.err.println("CartServlet错误: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "加载购物车失败: " + e.getMessage());
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    private void addToCart(HttpServletRequest request, HttpServletResponse response, int userId)
            throws ServletException, IOException {

        try {
            int productId = Integer.parseInt(request.getParameter("productId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));

            if (quantity <= 0) {
                quantity = 1;
            }

            // 检查商品是否存在
            Product product = productDAO.getProductById(productId);
            if (product == null) {
                request.setAttribute("errorMessage", "商品不存在");
                request.getRequestDispatcher("/error.jsp").forward(request, response);
                return;
            }
            
            // 检查商品是否有库存
            if (product.getStock() <= 0) {
                request.setAttribute("errorMessage", "该商品已缺货，无法添加到购物车");
                request.getRequestDispatcher("/error.jsp").forward(request, response);
                return;
            }

            // 检查是否已经在购物车中
            CartItem existingItem = cartDAO.getCartItem(userId, productId);

            if (existingItem != null) {
                // 更新数量
                existingItem.setQuantity(existingItem.getQuantity() + quantity);
                cartDAO.updateCartItem(existingItem);
            } else {
                // 添加到购物车
                CartItem cartItem = new CartItem(userId, productId, quantity);
                cartDAO.addToCart(cartItem);
            }

            // 调用showCartPage重新查询数据并转发
            showCartPage(request, response);

        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "参数错误");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    private void updateCartItem(HttpServletRequest request, HttpServletResponse response, int userId)
            throws ServletException, IOException {

        try {
            int cartId = Integer.parseInt(request.getParameter("cartId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));

            if (quantity <= 0) {
                // 如果数量小于等于0，删除该商品
                cartDAO.removeCartItem(cartId, userId);
            } else {
                CartItem cartItem = cartDAO.getCartItemById(cartId);

                if (cartItem != null && cartItem.getUserId() == userId) {
                    cartItem.setQuantity(quantity);
                    cartDAO.updateCartItem(cartItem);
                }
            }

            // 调用showCartPage重新查询数据并转发
            showCartPage(request, response);

        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "参数错误");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    private void removeCartItem(HttpServletRequest request, HttpServletResponse response, int userId)
            throws ServletException, IOException {

        try {
            int cartId = Integer.parseInt(request.getParameter("cartId"));
            cartDAO.removeCartItem(cartId, userId);

            // 调用showCartPage重新查询数据并转发
            showCartPage(request, response);

        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "参数错误");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    private void clearCart(HttpServletRequest request, HttpServletResponse response, int userId)
            throws ServletException, IOException {

        cartDAO.clearCart(userId);
        // 调用showCartPage重新查询数据并转发
        showCartPage(request, response);
    }
}