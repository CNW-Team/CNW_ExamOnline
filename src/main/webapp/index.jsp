<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %> <!-- THÊM DÒNG NÀY VÀO -->
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đăng Nhập</title>
</head>
<body>
    <div style="text-align: center; margin-top: 50px;">
        <h2>HỆ THỐNG TRẮC NGHIỆM ONLINE</h2>
        
        <p style="color: red;">${error}</p>
        
        <form action="login" method="post">
            <input type="text" name="username" placeholder="Tên đăng nhập" required> <br><br>
            <input type="password" name="password" placeholder="Mật khẩu" required> <br><br>
            <button type="submit">Đăng Nhập</button>
        </form>
    </div>
</body>
</html>