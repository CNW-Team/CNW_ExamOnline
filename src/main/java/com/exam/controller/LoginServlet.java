package com.exam.controller;

import com.exam.dao.UserDAO;
import com.exam.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    
    // GET: Hiển thị trang login
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Nếu đã đăng nhập rồi thì redirect
        if (req.getSession().getAttribute("currentUser") != null) {
            User user = (User) req.getSession().getAttribute("currentUser");
            if ("ADMIN".equals(user.getRole())) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            } else {
                resp.sendRedirect(req.getContextPath() + "/home.jsp");
            }
            return;
        }
        req.getRequestDispatcher("index.jsp").forward(req, resp);
    }

    // POST: Xử lý khi bấm nút Đăng nhập
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String u = req.getParameter("username");
        String p = req.getParameter("password");

        UserDAO dao = new UserDAO();
        User user = dao.login(u, p);

        if (user != null) {
            HttpSession session = req.getSession();
            session.setAttribute("currentUser", user);
            
            // Redirect theo role
            if ("ADMIN".equals(user.getRole())) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            } else {
                resp.sendRedirect(req.getContextPath() + "/student/exams");
            }
        } else {
            req.setAttribute("error", "Sai tài khoản hoặc mật khẩu!");
            req.getRequestDispatcher("index.jsp").forward(req, resp);
        }
    }
}