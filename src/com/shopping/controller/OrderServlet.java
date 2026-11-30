package com.shopping.controller;

import com.shopping.dao.CartDAO;
import com.shopping.dao.OrderDAO;
import com.shopping.dao.OrderItemDAO;
import com.shopping.dao.ProductDAO;
import com.shopping.dao.UserDAO;
import com.shopping.model.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.UUID;

@WebServlet("/order")
public class OrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private CartDAO cartDAO;
    private OrderDAO orderDAO;
    private OrderItemDAO orderItemDAO;
    private ProductDAO productDAO;
    private UserDAO userDAO;

    @Override
    public void init() {
        cartDAO = new CartDAO();
        orderDAO = new OrderDAO();
        orderItemDAO = new OrderItemDAO();
        productDAO = new ProductDAO();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置请求和响应编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");

        if (action == null) {
            response.sendRedirect(request.getContextPath() + "/order?action=list");
            return;
        }

        switch (action) {
            case "list":
                listUserOrders(request, response);
                break;
            case "detail":
                viewOrderDetail(request, response);
                break;
            case "confirm":
                showOrderConfirmPage(request, response);
                break;
            case "cancel":
                cancelOrder(request, response);
                break;
            case "pay":
                showPaymentPage(request, response);
                break;
            case "processPayment":
                processPayment(request, response);
                break;
            default:
                listUserOrders(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置请求和响应编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");

        if (action == null) {
            response.sendRedirect(request.getContextPath() + "/order?action=list");
            return;
        }

        switch (action) {
            case "create":
                createOrderFromCart(request, response);
                break;
            case "update":
                updateOrder(request, response);
                break;
            case "processPayment":
                processPayment(request, response);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/order?action=list");
                break;
        }
    }

    /**
     * 从购物车创建订单
     */
    private void createOrderFromCart(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=order-confirm.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        int orderId = 0; // 声明在外部，便于回滚使用

        try {
            List<CartItem> cartItems = new ArrayList<>();
            
            // 检查是否是立即购买
            String productIdParam = request.getParameter("productId");
            String quantityParam = request.getParameter("quantity");
            
            if (productIdParam != null && quantityParam != null) {
                // 立即购买逻辑
                int productId = Integer.parseInt(productIdParam);
                int quantity = Integer.parseInt(quantityParam);
                
                // 检查商品是否存在
                Product product = productDAO.getProductById(productId);
                if (product == null) {
                    request.setAttribute("errorMessage", "商品不存在");
                    request.getRequestDispatcher("/error.jsp").forward(request, response);
                    return;
                }
                
                // 检查库存
                if (quantity > product.getStock()) {
                    request.setAttribute("errorMessage", "商品库存不足，当前库存: " + product.getStock());
                    request.getRequestDispatcher("/error.jsp").forward(request, response);
                    return;
                }
                
                // 创建临时购物车项
                CartItem cartItem = new CartItem();
                cartItem.setUserId(userId);
                cartItem.setProductId(productId);
                cartItem.setQuantity(quantity);
                cartItem.setProduct(product);
                
                cartItems.add(cartItem);
            } else {
                // 从购物车获取商品
                cartItems = cartDAO.getCartItems(userId);
                if (cartItems.isEmpty()) {
                    System.out.println("OrderServlet: 购物车为空，无法创建订单");
                    request.setAttribute("errorMessage", "购物车为空，无法创建订单");
                    request.getRequestDispatcher("/cart.jsp").forward(request, response);
                    return;
                }
            }
            
            System.out.println("OrderServlet: 购物车中有 " + cartItems.size() + " 个商品");

            // 2. 获取收货地址
            String address = request.getParameter("address");
            if (address == null || address.trim().isEmpty()) {
                // 如果未提供，从用户信息中获取地址
                User user = userDAO.getUserById(userId);
                if (user != null && user.getAddress() != null && !user.getAddress().trim().isEmpty()) {
                    address = user.getAddress();
                    System.out.println("OrderServlet: 使用用户默认地址: " + address);
                } else {
                    System.out.println("OrderServlet: 收货地址为空");
                    request.setAttribute("errorMessage", "请填写收货地址");
                    request.getRequestDispatcher("/checkout.jsp").forward(request, response);
                    return;
                }
            }

            // 3. 生成订单号，使用UUID+时间戳组合
            String orderNumber = "ORD" +
                    new java.text.SimpleDateFormat("yyyyMMddHHmmss").format(new Date()) +
                    UUID.randomUUID().toString().substring(0, 6).toUpperCase();
            System.out.println("OrderServlet: 生成订单号: " + orderNumber);

            // 4. 计算订单总金额并创建订单对象
            BigDecimal totalAmount = BigDecimal.ZERO;
            Order order = new Order();
            order.setOrderNumber(orderNumber);
            order.setUserId(userId);
            order.setShippingAddress(address.trim());
            order.setPaymentMethod("alipay"); // 默认支付方式为支付宝
            order.setStatus("pending");

            // 设置Timestamp类型的now
            Timestamp now = new Timestamp(new Date().getTime());
            order.setCreatedAt(now);
            order.setUpdatedAt(now); // 同时设置updated_at

            // 5. 插入订单到数据库
            orderId = orderDAO.addOrder(order);
            if (orderId <= 0) {
                System.out.println("OrderServlet: 订单创建失败，orderId = " + orderId);
                request.setAttribute("errorMessage", "订单创建失败，请重试");
                request.getRequestDispatcher("/cart.jsp").forward(request, response);
                return;
            }
            System.out.println("OrderServlet: 订单创建成功，订单ID = " + orderId);
            order.setId(orderId);

            // 6. 创建订单项（计算全部totalPrice并累加）
            for (CartItem cartItem : cartItems) {
                Product product = productDAO.getProductById(cartItem.getProductId());
                if (product == null) {
                    System.out.println("警告：商品ID " + cartItem.getProductId() + " 不存在！");
                    continue;
                }

                // 检查库存（对于立即购买已在前面检查，这里是为了保险）
                if (cartItem.getQuantity() > product.getStock()) {
                    System.out.println("OrderServlet: 商品库存不足，商品ID = " + product.getId() +
                            "，库存 = " + product.getStock() + "，需求 = " + cartItem.getQuantity());
                    request.setAttribute("errorMessage",
                            "商品 \"" + product.getName() + "\" 库存不足，当前库存: " + product.getStock());

                    // 修复：先删除订单项，再删除订单
                    try {
                        // 删除已创建的订单项
                        orderItemDAO.deleteOrderItemsByOrderId(orderId);
                        // 删除已创建的订单
                        orderDAO.deleteOrder(orderId);
                        System.out.println("OrderServlet: 库存不足，已回滚订单和订单项");
                    } catch (Exception rollbackEx) {
                        System.err.println("OrderServlet: 回滚操作失败: " + rollbackEx.getMessage());
                    }

                    request.getRequestDispatcher("/cart.jsp").forward(request, response);
                    return;
                }

                // 创建订单项（注意：total_price由数据库自动生成，不需要手动设置）
                OrderItem orderItem = new OrderItem();
                orderItem.setOrderId(orderId);
                orderItem.setProductId(product.getId());
                orderItem.setProductName(product.getName()); // 保存商品名称
                orderItem.setQuantity(cartItem.getQuantity());
                orderItem.setPrice(product.getPrice());
                // 不再手动设置totalPrice，由数据库生成列自动计算

                // 插入订单项
                if (!orderItemDAO.addOrderItem(orderItem)) {
                    System.out.println("警告：订单项保存失败: " + product.getId());
                } else {
                    System.out.println("OrderServlet: 订单项保存成功，商品ID = " + product.getId());
                }

                // 累计总金额（使用商品价格和数量计算，与数据库生成逻辑一致）
                BigDecimal itemTotal = product.getPrice().multiply(new BigDecimal(cartItem.getQuantity()));
                totalAmount = totalAmount.add(itemTotal);

                // 减少商品库存
                product.setStock(product.getStock() - cartItem.getQuantity());
                if (productDAO.updateProduct(product)) {
                    System.out.println("OrderServlet: 商品库存更新成功，商品ID = " + product.getId());
                }
            }

            // 7. 更新订单总金额
            order.setTotalAmount(totalAmount);
            if (!orderDAO.updateOrder(order)) {
                System.out.println("警告：订单总金额更新失败: " + orderId);
            } else {
                System.out.println("OrderServlet: 订单总金额更新成功: " + totalAmount);
            }

            // 8. 如果不是立即购买，清空购物车
            if (productIdParam == null || quantityParam == null) {
                if (cartDAO.clearCart(userId)) {
                    System.out.println("OrderServlet: 购物车清空成功");
                } else {
                    System.out.println("OrderServlet: 购物车清空失败");
                }
            }

            // 9. 跳转到订单确认页面
            System.out.println("OrderServlet: 订单创建完成，跳转到订单确认页面");
            // 获取订单项+完整商品信息/总价
            List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(orderId);
            for (OrderItem item : orderItems) {
                Product product = productDAO.getProductById(item.getProductId());
                item.setProduct(product);
                // 注意：total_price由数据库生成列自动计算，不需要手动设置
            }
            
            // 获取用户信息
            User user = userDAO.getUserById(userId);
            
            request.setAttribute("order", order);
            request.setAttribute("orderItems", orderItems);
            request.setAttribute("user", user);
            
            request.getRequestDispatcher("/order-confirm.jsp").forward(request, response);

        } catch (Exception e) {
            System.err.println("OrderServlet错误 - 订单创建失败: " + e.getMessage());
            e.printStackTrace();

            // 回滚操作（如果订单已创建但出现异常）
            if (orderId > 0) {
                try {
                    // 删除订单项
                    orderItemDAO.deleteOrderItemsByOrderId(orderId);
                    // 删除订单
                    orderDAO.deleteOrder(orderId);
                    System.out.println("OrderServlet: 异常回滚，已删除订单和订单项");
                } catch (Exception rollbackEx) {
                    System.err.println("OrderServlet: 异常回滚失败: " + rollbackEx.getMessage());
                }
            }

            request.setAttribute("errorMessage", "订单创建失败: " + e.getMessage());
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    /**
     * 显示订单确认页面（处理立即购买）
     */
    private void showOrderConfirmPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=order-confirm.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            // 检查是否有productId和quantity参数（立即购买）
            String productIdParam = request.getParameter("productId");
            String quantityParam = request.getParameter("quantity");
            
            List<CartItem> cartItems = new ArrayList<>();
            
            if (productIdParam != null && quantityParam != null) {
                // 立即购买逻辑
                int productId = Integer.parseInt(productIdParam);
                int quantity = Integer.parseInt(quantityParam);
                
                // 检查商品是否存在
                Product product = productDAO.getProductById(productId);
                if (product == null) {
                    request.setAttribute("errorMessage", "商品不存在");
                    request.getRequestDispatcher("/error.jsp").forward(request, response);
                    return;
                }
                
                // 检查库存
                if (quantity > product.getStock()) {
                    request.setAttribute("errorMessage", "商品库存不足，当前库存: " + product.getStock());
                    request.getRequestDispatcher("/error.jsp").forward(request, response);
                    return;
                }
                
                // 创建临时购物车项
                CartItem cartItem = new CartItem();
                cartItem.setUserId(userId);
                cartItem.setProductId(productId);
                cartItem.setQuantity(quantity);
                cartItem.setProduct(product);
                
                // 计算总价
                BigDecimal totalPrice = product.getPrice().multiply(new BigDecimal(quantity));
                cartItem.setTotalPrice(totalPrice);
                
                cartItems.add(cartItem);
            } else {
                // 从购物车获取商品
                cartItems = cartDAO.getCartItems(userId);
                
                // 补全商品信息+计算总价格
                for (CartItem item : cartItems) {
                    if (item.getProduct() == null) {
                        item.setProduct(productDAO.getProductById(item.getProductId()));
                    }
                    if (item.getProduct() != null && item.getProduct().getPrice() != null) {
                        // 确保CartItem的totalPrice字段有值
                        BigDecimal itemTotal = item.getProduct().getPrice().multiply(new BigDecimal(item.getQuantity()));
                        item.setTotalPrice(itemTotal);
                    }
                }
            }

            // 计算总金额
            BigDecimal total = BigDecimal.ZERO;
            for (CartItem item : cartItems) {
                if (item.getProduct() != null && item.getProduct().getPrice() != null) {
                    total = total.add(item.getTotalPrice());
                }
            }

            // 获取用户信息及收货地址
            User user = userDAO.getUserById(userId);

            request.setAttribute("cartItems", cartItems);
            request.setAttribute("total", total);
            request.setAttribute("user", user);
            
            // 如果是立即购买，添加标识
            if (productIdParam != null && quantityParam != null) {
                request.setAttribute("isBuyNow", true);
            }

            request.getRequestDispatcher("/checkout.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "加载确认页失败: " + e.getMessage());
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    /**
     * 查看订单详情
     */
    private void viewOrderDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=" + java.net.URLEncoder.encode("order?action=detail&id=" + request.getParameter("id"), "UTF-8"));
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            int orderId = Integer.parseInt(request.getParameter("id"));

            // 获取订单
            Order order = orderDAO.getOrderById(orderId);
            if (order == null) {
                request.setAttribute("errorMessage", "订单不存在");
                request.getRequestDispatcher("/error.jsp").forward(request, response);
                return;
            }

            // 验证订单归属
            if (order.getUserId() != userId) {
                request.setAttribute("errorMessage", "无权查看该订单");
                request.getRequestDispatcher("/error.jsp").forward(request, response);
                return;
            }

            // 获取订单项+完整商品信息/总价
            List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(orderId);
            for (OrderItem item : orderItems) {
                Product product = productDAO.getProductById(item.getProductId());
                item.setProduct(product);
                // 注意：total_price由数据库生成列自动计算，不需要手动设置
            }

            // 获取用户信息
            User user = userDAO.getUserById(userId);

            request.setAttribute("order", order);
            request.setAttribute("orderItems", orderItems);
            request.setAttribute("user", user);

            request.getRequestDispatcher("/order-detail.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "无效的订单ID");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "查看订单详情失败: " + e.getMessage());
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    /**
     * 查看用户订单列表（用于order-list.jsp显示statusText/canCancel）
     */
    private void listUserOrders(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=" + java.net.URLEncoder.encode("order?action=list", "UTF-8"));
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            List<Order> orders = orderDAO.getOrdersByUserId(userId);

            // 为每个订单补充完整的订单项+商品信息+总价
            for (Order order : orders) {
                List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(order.getId());
                // 补全订单项的商品信息和totalPrice
                for (OrderItem item : orderItems) {
                    Product product = productDAO.getProductById(item.getProductId());
                    item.setProduct(product);
                    // 注意：total_price由数据库生成列自动计算，不需要手动设置
                }
                order.setOrderItems(orderItems);
            }

            // 获取用户信息
            User user = userDAO.getUserById(userId);

            request.setAttribute("orders", orders);
            request.setAttribute("user", user);

            // 检查是否有成功信息（表示刚创建订单）
            String success = request.getParameter("success");
            if ("1".equals(success)) {
                request.setAttribute("successMessage", "订单创建成功！");
            }

            request.getRequestDispatcher("/order-list.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "查看订单列表失败: " + e.getMessage());
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    /**
     * 取消订单（增加canCancel逻辑+恢复库存）
     */
    private void cancelOrder(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            int orderId = Integer.parseInt(request.getParameter("id"));

            // 获取订单
            Order order = orderDAO.getOrderById(orderId);
            if (order == null || order.getUserId() != userId) {
                request.setAttribute("errorMessage", "订单不存在或无权操作");
                request.getRequestDispatcher("/error.jsp").forward(request, response);
                return;
            }

            // 验证订单状态是否允许取消（调用Order的canCancel()方法）
            if (!order.canCancel()) {
                request.setAttribute("errorMessage", "当前订单状态不允许取消，只有待支付和处理中的订单才可取消");
                response.sendRedirect(request.getContextPath() + "/order?action=detail&id=" + orderId);
                return;
            }

            // 更新订单状态为已取消
            order.setStatus("cancelled");
            if (orderDAO.updateOrder(order)) {
                // 恢复商品库存
                List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(orderId);
                for (OrderItem item : orderItems) {
                    Product product = productDAO.getProductById(item.getProductId());
                    if (product != null) {
                        product.setStock(product.getStock() + item.getQuantity());
                        productDAO.updateProduct(product);
                    }
                }
                // 跳转时携带成功信息
                response.sendRedirect(request.getContextPath() + "/order?action=detail&id=" + orderId + "&success=1");
            } else {
                request.setAttribute("errorMessage", "订单取消失败");
                request.getRequestDispatcher("/order-detail.jsp").forward(request, response);
            }

        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "无效的订单ID");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "取消订单失败: " + e.getMessage());
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    /**
     * 显示支付页面
     */
    private void showPaymentPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

    HttpSession session = request.getSession(false);
    if (session == null || session.getAttribute("userId") == null) {
        System.out.println("显示支付页面：用户未登录，重定向到登录页面");
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    int userId = (Integer) session.getAttribute("userId");

    try {
        // 更安全地获取订单ID
        String idParam = request.getParameter("id");
        System.out.println("显示支付页面：收到订单ID参数: " + idParam);
        if (idParam == null || idParam.trim().isEmpty()) {
            System.out.println("显示支付页面：订单ID为空");
            request.setAttribute("errorMessage", "订单ID不能为空");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
            return;
        }
        
        int orderId = Integer.parseInt(idParam);
        System.out.println("显示支付页面：解析订单ID为: " + orderId);

        // 获取订单
        System.out.println("显示支付页面：开始获取订单信息");
        Order order = orderDAO.getOrderById(orderId);
        if (order == null) {
            System.out.println("显示支付页面：订单不存在，订单ID: " + orderId);
            request.setAttribute("errorMessage", "订单不存在");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
            return;
        }
        
        if (order.getUserId() != userId) {
            System.out.println("显示支付页面：用户无权操作此订单，用户ID: " + userId + ", 订单用户ID: " + order.getUserId());
            request.setAttribute("errorMessage", "订单不存在或无权操作");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
            return;
        }

        // 验证订单状态是否为待支付
        System.out.println("显示支付页面：订单状态为: " + order.getStatus());
        if (!"pending".equals(order.getStatus())) {
            System.out.println("显示支付页面：订单状态不允许支付");
            request.setAttribute("errorMessage", "订单当前状态不可支付，只有待支付订单才可支付");
            response.sendRedirect(request.getContextPath() + "/order?action=detail&id=" + orderId);
            return;
        }

        // 获取订单项
        System.out.println("显示支付页面：开始获取订单项");
        List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(orderId);
        
        // 获取用户信息
        System.out.println("显示支付页面：开始获取用户信息");
        User user = userDAO.getUserById(userId);

        request.setAttribute("order", order);
        request.setAttribute("orderItems", orderItems);
        request.setAttribute("user", user);
        
        System.out.println("显示支付页面：转发到payment.jsp");
        request.getRequestDispatcher("/payment.jsp").forward(request, response);

    } catch (NumberFormatException e) {
        System.out.println("显示支付页面：订单ID格式错误: " + e.getMessage());
        request.setAttribute("errorMessage", "无效的订单ID");
        request.getRequestDispatcher("/error.jsp").forward(request, response);
    } catch (Exception e) {
        System.out.println("显示支付页面：发生异常: " + e.getMessage());
        e.printStackTrace();
        request.setAttribute("errorMessage", "加载支付页面失败: " + e.getMessage());
        request.getRequestDispatcher("/error.jsp").forward(request, response);
    }
}

    /**
     * 处理支付
     */
    private void processPayment(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

    HttpSession session = request.getSession(false);
    if (session == null || session.getAttribute("userId") == null) {
        System.out.println("支付处理：用户未登录，重定向到登录页面");
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    int userId = (Integer) session.getAttribute("userId");
    String paymentMethod = null;

    try {
        // 更安全地获取订单ID
        String idParam = request.getParameter("id");
        System.out.println("支付处理：收到订单ID参数: " + idParam);
        if (idParam == null || idParam.trim().isEmpty()) {
            System.out.println("支付处理：订单ID为空");
            request.setAttribute("errorMessage", "订单ID不能为空");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
            return;
        }
        
        int orderId = Integer.parseInt(idParam);
        System.out.println("支付处理：解析订单ID为: " + orderId);
        paymentMethod = request.getParameter("paymentMethod");
        System.out.println("支付处理：收到支付方式: " + paymentMethod);

        // 获取订单
        System.out.println("支付处理：开始获取订单信息");
        Order order = orderDAO.getOrderById(orderId);
        if (order == null) {
            System.out.println("支付处理：订单不存在，订单ID: " + orderId);
            request.setAttribute("errorMessage", "订单不存在");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
            return;
        }
        
        if (order.getUserId() != userId) {
            System.out.println("支付处理：用户无权操作此订单，用户ID: " + userId + ", 订单用户ID: " + order.getUserId());
            request.setAttribute("errorMessage", "订单不存在或无权操作");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
            return;
        }

        // 验证订单状态是否为待支付
        System.out.println("支付处理：订单状态为: " + order.getStatus());
        if (!"pending".equals(order.getStatus())) {
            System.out.println("支付处理：订单状态不允许支付");
            request.setAttribute("errorMessage", "订单当前状态不可支付，只有待支付订单才可支付");
            response.sendRedirect(request.getContextPath() + "/order?action=detail&id=" + orderId);
            return;
        }

        // 更新订单状态为处理中/已支付，并记录支付方式
        System.out.println("支付处理：更新订单状态为processing");
        order.setStatus("processing");
        if (paymentMethod != null && !paymentMethod.isEmpty()) {
            System.out.println("支付处理：设置支付方式为: " + paymentMethod);
            order.setPaymentMethod(paymentMethod);
        }
        
        System.out.println("支付处理：开始更新订单");
        if (orderDAO.updateOrder(order)) {
            // 记录支付日志
            System.out.println("订单支付成功，订单ID: " + orderId + ", 支付方式: " + paymentMethod);
            
            // 重定向到订单列表页面并带上支付成功的参数（使用英文避免编码问题）
            System.out.println("支付处理：重定向到订单列表页面");
            response.sendRedirect(request.getContextPath() + "/order?action=list&paymentSuccess=true");
        } else {
            System.out.println("支付处理：订单更新失败");
            request.setAttribute("errorMessage", "支付处理失败");
            // 重新显示支付页面
            List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(orderId);
            User user = userDAO.getUserById(userId);
            request.setAttribute("order", order);
            request.setAttribute("orderItems", orderItems);
            request.setAttribute("user", user);
            request.getRequestDispatcher("/payment.jsp").forward(request, response);
        }

    } catch (NumberFormatException e) {
        System.out.println("支付处理：订单ID格式错误: " + e.getMessage());
        request.setAttribute("errorMessage", "无效的订单ID");
        request.getRequestDispatcher("/error.jsp").forward(request, response);
    } catch (Exception e) {
        System.out.println("支付处理：发生异常: " + e.getMessage());
        e.printStackTrace();
        request.setAttribute("errorMessage", "支付处理失败: " + e.getMessage());
        request.getRequestDispatcher("/error.jsp").forward(request, response);
    }
}

    /**
     * 更新订单（修改收货地址等）
     */
    private void updateOrder(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            int orderId = Integer.parseInt(request.getParameter("id"));
            String address = request.getParameter("address");

            if (address == null || address.trim().isEmpty()) {
                request.setAttribute("errorMessage", "收货地址不能为空");
                response.sendRedirect(request.getContextPath() + "/order?action=detail&id=" + orderId);
                return;
            }

            // 获取订单
            Order order = orderDAO.getOrderById(orderId);
            if (order == null || order.getUserId() != userId) {
                request.setAttribute("errorMessage", "订单不存在或无权操作");
                request.getRequestDispatcher("/error.jsp").forward(request, response);
                return;
            }

            // 验证订单状态是否允许修改
            if (!"pending".equals(order.getStatus())) {
                request.setAttribute("errorMessage", "当前订单状态不允许修改，只有待支付订单才可修改");
                response.sendRedirect(request.getContextPath() + "/order?action=detail&id=" + orderId);
                return;
            }

            // 更新收货地址
            order.setShippingAddress(address.trim());
            if (orderDAO.updateOrder(order)) {
                response.sendRedirect(request.getContextPath() + "/order?action=detail&id=" + orderId + "&success=3");
            } else {
                request.setAttribute("errorMessage", "收货地址更新失败");
                request.getRequestDispatcher("/order-detail.jsp").forward(request, response);
            }

        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "无效的订单ID");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "更新订单失败: " + e.getMessage());
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }
}