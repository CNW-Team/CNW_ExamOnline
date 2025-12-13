<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page isELIgnored="false" %>

<!DOCTYPE html>
<html lang ="vi">
<head>
    <title>Quản Lý Môn Học</title>
    <style>
        /* Thay thế cho border, cellpadding, cellspacing */
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid black; padding: 10px; }
    </style>
</head>
<body>
    <h2>Danh Sách Môn Học</h2>
    <a href="home.jsp">Back to Home</a> | <a href="#">Thêm Môn Mới</a>
    <br><br>

    <table>
        <tr>
            <th>ID</th>
            <th>Mã Môn</th>
            <th>Tên Môn</th>
            <th>Trạng Thái</th>
            <th>Hành Động</th>
        </tr>
        <!-- Vòng lặp duyệt danh sách -->
        <c:forEach items="${listS}" var="s">
            <tr>
                <td>${s.subjectId}</td>
                <td>${s.subjectCode}</td>
                <td>${s.subjectName}</td>
                <td>${s.status}</td>
                <td>
                    <a href="#">Sửa</a> | <a href="#">Xóa</a>
                </td>
            </tr>
        </c:forEach>
    </table>
</body>
</html>