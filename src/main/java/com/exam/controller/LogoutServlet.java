package com.exam.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/logout") // Đường dẫn này khớp với href="logout" bên JSP
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // 1. Lấy phiên làm việc hiện tại
        HttpSession session = req.getSession();

        // 2. Hủy session (Xóa sạch thông tin user đã đăng nhập)
        if (session != null) {
            session.invalidate();
        }

        // 3. Đá về trang đăng nhập
        resp.sendRedirect("index.jsp");
    }
}