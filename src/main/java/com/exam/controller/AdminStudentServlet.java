package com.exam.controller;

import com.exam.dao.ClassDAO;
import com.exam.dao.ResultDAO;
import com.exam.dao.UserDAO;
import com.exam.model.Classes;
import com.exam.model.Result;
import com.exam.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/students")
public class AdminStudentServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();
    private ClassDAO classDAO = new ClassDAO();
    private ResultDAO resultDAO = new ResultDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "list";

        switch (action) {
            case "new":
                showForm(request, response, null);
                break;
            case "edit":
                int editId = Integer.parseInt(request.getParameter("id"));
                showForm(request, response, userDAO.getById(editId));
                break;
            case "history":
                showExamHistory(request, response);
                break;
            case "ban":
                userDAO.updateStatus(Integer.parseInt(request.getParameter("id")), "BANNED");
                request.getSession().setAttribute("successMessage", "Đã khóa tài khoản sinh viên!");
                redirectBack(request, response);
                break;
            case "unban":
                userDAO.updateStatus(Integer.parseInt(request.getParameter("id")), "ACTIVE");
                request.getSession().setAttribute("successMessage", "Đã mở khóa tài khoản!");
                redirectBack(request, response);
                break;
            case "resetPassword":
                userDAO.resetPassword(Integer.parseInt(request.getParameter("id")));
                request.getSession().setAttribute("successMessage", "Đã reset mật khẩu về mặc định!");
                redirectBack(request, response);
                break;
            case "delete":
                userDAO.delete(Integer.parseInt(request.getParameter("id")));
                request.getSession().setAttribute("successMessage", "Đã xóa sinh viên!");
                redirectBack(request, response);
                break;
            default:
                listStudents(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("userId");
        
        User student = new User();
        if (idStr != null && !idStr.isEmpty()) {
            student.setUserId(Integer.parseInt(idStr));
        }
        student.setStudentCode(request.getParameter("studentCode"));
        student.setFullName(request.getParameter("fullName"));
        student.setEmail(request.getParameter("email"));
        student.setPhone(request.getParameter("phone"));
        student.setRole("STUDENT");
        student.setStatus(request.getParameter("status"));
        
        String classIdStr = request.getParameter("classId");
        if (classIdStr != null && !classIdStr.isEmpty()) {
            student.setClassId(Integer.parseInt(classIdStr));
        }
        
        try {
            if (student.getUserId() == 0) {
                // New student - set username and default password
                student.setUsername(student.getStudentCode());
                student.setPassword("123456"); 
                userDAO.create(student);
                request.getSession().setAttribute("successMessage", "Thêm sinh viên thành công!");
            } else {
                userDAO.update(student);
                request.getSession().setAttribute("successMessage", "Cập nhật sinh viên thành công!");
            }
        } catch (Exception e) {
            request.getSession().setAttribute("errorMessage", "Lỗi: " + e.getMessage());
        }
        
        String redirectClassId = request.getParameter("redirectClassId");
        if (redirectClassId != null && !redirectClassId.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/classes?action=view&id=" + redirectClassId);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/students");
        }
    }

    private void listStudents(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        String classIdStr = request.getParameter("classId");
        Integer classId = (classIdStr != null && !classIdStr.isEmpty()) ? Integer.parseInt(classIdStr) : null;
        
        List<User> students = userDAO.searchStudents(keyword, classId);
        List<Classes> classes = classDAO.getAllClasses();
        
        request.setAttribute("students", students);
        request.setAttribute("classes", classes);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/admin/students/list.jsp").forward(request, response);
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, User student)
            throws ServletException, IOException {
        request.setAttribute("student", student);
        request.setAttribute("classes", classDAO.getAllClasses());
        request.setAttribute("isEdit", student != null);
        request.setAttribute("redirectClassId", request.getParameter("redirectClassId"));
        request.getRequestDispatcher("/admin/students/form.jsp").forward(request, response);
    }

    private void showExamHistory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int userId = Integer.parseInt(request.getParameter("id"));
        User student = userDAO.getById(userId);
        
        if (student == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy sinh viên!");
            response.sendRedirect(request.getContextPath() + "/admin/students");
            return;
        }
        
        List<Result> results = resultDAO.getResultsByUser(userId);
        
        request.setAttribute("student", student);
        request.setAttribute("results", results);
        request.setAttribute("redirectClassId", request.getParameter("redirectClassId"));
        request.getRequestDispatcher("/admin/students/history.jsp").forward(request, response);
    }

    private void redirectBack(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String classId = request.getParameter("classId");
        if (classId != null && !classId.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/classes?action=view&id=" + classId);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/students");
        }
    }
}
