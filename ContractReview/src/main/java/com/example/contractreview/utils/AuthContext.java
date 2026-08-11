package com.example.contractreview.utils;

import com.example.contractreview.enums.UserRole;

/**
 * 请求上下文
 * 由 AuthorizationFilter 在请求进入时从请求头解析用户信息并写入，
 * 业务层可直接获取，无需再通过接口参数传递 Authorization。
 */
public final class AuthContext {

    private static final ThreadLocal<String> AUTHORIZATION = new ThreadLocal<>();
    private static final ThreadLocal<Integer> USER_ID = new ThreadLocal<>();
    private static final ThreadLocal<String> USERNAME = new ThreadLocal<>();
    private static final ThreadLocal<String> ROLE = new ThreadLocal<>();

    private AuthContext() {
    }

    /**
     * 写入当前请求的认证信息
     *
     * @param authorization 原始 Authorization 头值（含 Bearer 前缀）
     * @param userId        用户ID
     * @param username      用户名
     * @param role          角色
     */
    public static void set(String authorization, Integer userId, String username, String role) {
        AUTHORIZATION.set(authorization);
        USER_ID.set(userId);
        USERNAME.set(username);
        ROLE.set(role);
    }

    /**
     * 获取当前请求的原始 Authorization 头值（含 Bearer 前缀）
     */
    public static String getAuthorization() {
        return AUTHORIZATION.get();
    }

    /**
     * 获取当前请求的用户ID
     */
    public static Integer getUserId() {
        return USER_ID.get();
    }

    /**
     * 获取当前请求的用户名
     */
    public static String getUsername() {
        return USERNAME.get();
    }

    /**
     * 获取当前请求的用户角色
     */
    public static String getRole() {
        return ROLE.get();
    }

    /**
     * 清理当前线程的上下文（请求结束时调用）
     */
    public static void clear() {
        AUTHORIZATION.remove();
        USER_ID.remove();
        USERNAME.remove();
        ROLE.remove();
    }

    /**
     * 供工具类解析用户角色是否管理员
     */
    public static boolean isAdmin() {
        return UserRole.ADMIN.getCode().equals(getRole());
    }
}
