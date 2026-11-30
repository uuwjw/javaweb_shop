package com.shopping.util;

import com.shopping.model.User;

import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

/**
 * 管理员权限与订单状态流转工具类。
 * 所有管理员身份判断都以服务端 session 为准，禁止通过 URL 参数判断。
 */
public final class AdminAuthUtil {

    public static final String SESSION_ADMIN = "adminUser";
    public static final String SESSION_IS_ADMIN = "isAdmin";
    public static final String SESSION_MUST_CHANGE = "adminMustChangePassword";

    // 数据库 orders.status 仅允许以下状态值
    public static final List<String> ALL_STATUSES = Collections.unmodifiableList(
            Arrays.asList("pending", "processing", "shipped", "delivered", "cancelled"));

    private AdminAuthUtil() {
    }

    /** 判断当前 session 是否为已登录管理员（同时校验角色） */
    public static boolean isAdmin(HttpSession session) {
        if (session == null) {
            return false;
        }
        Object flag = session.getAttribute(SESSION_IS_ADMIN);
        Object user = session.getAttribute(SESSION_ADMIN);
        return Boolean.TRUE.equals(flag)
                && user instanceof User
                && ((User) user).isAdmin();
    }

    /** 获取当前管理员 */
    public static User getAdmin(HttpSession session) {
        if (!isAdmin(session)) {
            return null;
        }
        return (User) session.getAttribute(SESSION_ADMIN);
    }

    /** 是否需要强制修改密码 */
    public static boolean mustChangePassword(HttpSession session) {
        if (session == null) {
            return false;
        }
        return Boolean.TRUE.equals(session.getAttribute(SESSION_MUST_CHANGE));
    }

    /** 解析正整数，非法值返回 -1 */
    public static int parsePositiveInt(String value) {
        if (value == null || value.trim().isEmpty()) {
            return -1;
        }
        try {
            int parsed = Integer.parseInt(value.trim());
            return parsed > 0 ? parsed : -1;
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    /** 解析分页页码，最小为 1 */
    public static int parsePage(String value) {
        if (value == null || value.trim().isEmpty()) {
            return 1;
        }
        try {
            int parsed = Integer.parseInt(value.trim());
            return parsed > 0 ? parsed : 1;
        } catch (NumberFormatException e) {
            return 1;
        }
    }

    /** 是否为合法订单状态值 */
    public static boolean isValidStatus(String status) {
        return status != null && ALL_STATUSES.contains(status);
    }

    /** 获取当前状态允许流转到的下一批状态 */
    public static List<String> getNextStatuses(String current) {
        List<String> next = new ArrayList<>();
        if (current == null) {
            return next;
        }
        switch (current) {
            case "pending":
                next.add("processing");
                next.add("cancelled");
                break;
            case "processing":
                next.add("shipped");
                next.add("cancelled");
                break;
            case "shipped":
                next.add("delivered");
                break;
            // delivered / cancelled 为终态，不允许再流转
            default:
                break;
        }
        return next;
    }

    /** 校验订单状态流转是否合法 */
    public static boolean isValidTransition(String from, String to) {
        return getNextStatuses(from).contains(to);
    }

    /** 订单状态中文文本 */
    public static String getStatusText(String status) {
        if (status == null) {
            return "未知";
        }
        switch (status) {
            case "pending": return "待付款";
            case "processing": return "待发货";
            case "shipped": return "已发货";
            case "delivered": return "已完成";
            case "cancelled": return "已取消";
            default: return status;
        }
    }
}
