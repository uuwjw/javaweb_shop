package com.shopping.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // 数据库连接参数
    private static final String USER = "root";
    private static final String PASSWORD = "123456";
    
    // 基础URL，不包含版本特定参数
    private static final String BASE_URL = "jdbc:mysql://localhost:3306/shopping_db";
    
    // 驱动类，先尝试使用MySQL 8.0驱动，如果失败则使用MySQL 5.7驱动
    private static String DRIVER;
    
    static {
        // 初始化驱动，兼容MySQL 5.7和8.0
        try {
            // 先尝试MySQL 8.0驱动
            DRIVER = "com.mysql.cj.jdbc.Driver";
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            try {
                // 如果MySQL 8.0驱动失败，尝试MySQL 5.7驱动
                DRIVER = "com.mysql.jdbc.Driver";
                Class.forName(DRIVER);
            } catch (ClassNotFoundException ex) {
                System.err.println("无法加载MySQL驱动：" + ex.getMessage());
                ex.printStackTrace();
            }
        }
    }
    
    /**
     * 获取数据库连接，兼容多个MySQL版本
     * @return Connection 对象
     * @throws SQLException SQL异常
     */
    public static Connection getConnection() throws SQLException {
        String url = buildUrl();
        return DriverManager.getConnection(url, USER, PASSWORD);
    }
    
    /**
     * 根据驱动类型构建兼容的URL
     * @return 完整的数据库连接URL
     */
    private static String buildUrl() {
        StringBuilder urlBuilder = new StringBuilder(BASE_URL);
        
        // 添加基础参数，兼容所有版本
        urlBuilder.append("?useSSL=false")
                 .append("&characterEncoding=UTF-8")
                 .append("&useUnicode=true")
                 .append("&connectTimeout=5000")
                 .append("&socketTimeout=10000")
                 .append("&autoReconnect=true")
                 .append("&failOverReadOnly=false")
                 .append("&maxReconnects=3");
        
        // 如果是MySQL 8.0驱动，添加特定参数
        if (DRIVER.equals("com.mysql.cj.jdbc.Driver")) {
            urlBuilder.append("&serverTimezone=UTC")
                     .append("&allowPublicKeyRetrieval=true")
                     .append("&cachePrepStmts=true")
                     .append("&prepStmtCacheSize=250")
                     .append("&prepStmtCacheSqlLimit=2048")
                     .append("&useServerPrepStmts=true")
                     .append("&useLocalSessionState=true")
                     .append("&rewriteBatchedStatements=true")
                     .append("&cacheResultSetMetadata=true")
                     .append("&cacheServerConfiguration=true")
                     .append("&elideSetAutoCommits=true")
                     .append("&maintainTimeStats=false")
                     .append("&useUnbufferedInput=false")
                     .append("&useReadAheadInput=false")
                     .append("&useSSL=false");
        } else {
            // MySQL 5.7及以下驱动特定参数
            urlBuilder.append("&useOldAliasMetadataBehavior=true")
                     .append("&cachePrepStmts=true")
                     .append("&prepStmtCacheSize=250")
                     .append("&prepStmtCacheSqlLimit=2048")
                     .append("&useServerPrepStmts=true")
                     .append("&useSSL=false");
        }
        
        return urlBuilder.toString();
    }
    
    /**
     * 关闭数据库连接
     * @param conn 要关闭的Connection对象
     */
    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                System.err.println("关闭数据库连接失败：" + e.getMessage());
                e.printStackTrace();
            }
        }
    }
}