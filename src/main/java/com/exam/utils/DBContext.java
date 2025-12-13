package com.exam.utils;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBContext {
    public static Connection getConnection() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Sửa tham số cuối cùng thành chuỗi rỗng ""
            return DriverManager.getConnection("jdbc:mysql://localhost:3307/exam_db", "root", ""); 
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
}