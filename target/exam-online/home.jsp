<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page isELIgnored="false" %>

<%
    // Kiểm tra nếu chưa đăng nhập thì đá về trang login
    if (session.getAttribute("currentUser") == null) {
        response.sendRedirect("index.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Trang Chủ - Hệ Thống Thi Trắc Nghiệm</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .header { display: flex; justify-content: space-between; background: #eee; padding: 10px; }
        .menu { margin-top: 20px; }
        .menu a { display: inline-block; padding: 10px 20px; background: #007bff; color: white; text-decoration: none; margin-right: 10px; border-radius: 5px; }
        .menu a:hover { background: #0056b3; }
        .role-badge { background: orange; padding: 2px 5px; border-radius: 3px; font-size: 0.8em; font-weight: bold; }
    </style>
</head>
<body>
    <div class="header">
        <div>
            Xin chào, <b>${sessionScope.currentUser.fullName}</b>
            <span class="role-badge">${sessionScope.currentUser.role}</span>
        </div>
        <a href="logout" style="color: red;">Đăng xuất</a>
    </div>

    <h1>Dashboard điều khiển</h1>

    <div class="menu">
        <!-- MENU DÀNH CHO ADMIN -->
        <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
            <h3>Quản Lý Đào Tạo</h3>
            <a href="subjects">📚 Quản lý Môn Học</a>
            <a href="questions">❓ Ngân hàng Câu Hỏi</a>
            <a href="exams">📝 Quản lý Đề Thi</a>
            <a href="users">👥 Quản lý Người Dùng</a>
        </c:if>

        <!-- MENU DÀNH CHO STUDENT -->
        <c:if test="${sessionScope.currentUser.role == 'STUDENT'}">
            <h3>Khu Vực Thi</h3>
            <a href="available-exams">✍️ Vào Thi Ngay</a>
            <a href="history">clock Lịch sử thi</a>
        </c:if>
    </div>
</body>
</html>