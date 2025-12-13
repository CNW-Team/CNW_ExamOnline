package com.exam.controller;

import com.exam.dao.ClassDAO;
import com.exam.dao.UserDAO;
import com.exam.model.Classes;
import com.exam.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * Servlet xử lý quản lý sinh viên
 */
@WebServlet("/admin/students")
public class StudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;
    private ClassDAO classDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        classDAO = new ClassDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getSession().getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null)
            action = "list";

        switch (action) {
            case "new":
                showNewForm(request, response);
                break;
            case "edit":
                showEditForm(request, response);
                break;
            case "delete":
                deleteStudent(request, response);
                break;
            case "ban":
                banStudent(request, response);
                break;
            case "unban":
                unbanStudent(request, response);
                break;
            case "resetPassword":
                resetPassword(request, response);
                break;
            case "list":
            default:
                listStudents(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (request.getSession().getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("create".equals(action)) {
            createStudent(request, response);
        } else if ("update".equals(action)) {
            updateStudent(request, response);
        }
    }

    private void listStudents(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String classIdStr = request.getParameter("classId");
        List<User> list;

        if (classIdStr != null && !classIdStr.isEmpty()) {
            int classId = Integer.parseInt(classIdStr);
            list = userDAO.getStudentsByClass(classId);
            Classes cls = classDAO.getById(classId);
            request.setAttribute("selectedClass", cls);
        } else if (keyword != null && !keyword.trim().isEmpty()) {
            list = userDAO.searchStudents(keyword.trim());
            request.setAttribute("keyword", keyword);
        } else {
            list = userDAO.getAllStudents();
        }

        // Lấy danh sách lớp để hiển thị filter
        request.setAttribute("classList", classDAO.getActiveClasses());
        request.setAttribute("students", list);
        request.getRequestDispatcher("/admin/students/list.jsp").forward(request, response);
    }

    private void showNewForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("student", new User());
        request.setAttribute("isEdit", false);
        request.setAttribute("classList", classDAO.getActiveClasses());
        request.getRequestDispatcher("/admin/students/form.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        User student = userDAO.getById(id);

        if (student == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy sinh viên!");
            response.sendRedirect(request.getContextPath() + "/admin/students");
            return;
        }

        request.setAttribute("student", student);
        request.setAttribute("isEdit", true);
        request.setAttribute("classList", classDAO.getActiveClasses());
        request.getRequestDispatcher("/admin/students/form.jsp").forward(request, response);
    }

    private void createStudent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String studentCode = request.getParameter("studentCode").trim().toUpperCase();
        String fullName = request.getParameter("fullName").trim();
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String classIdStr = request.getParameter("classId");

        // Kiểm tra mã SV đã tồn tại
        if (userDAO.getByStudentCode(studentCode) != null) {
            request.setAttribute("errorMessage", "Mã sinh viên đã tồn tại!");
            request.setAttribute("student", createUserFromParams(request));
            request.setAttribute("isEdit", false);
            request.setAttribute("classList", classDAO.getActiveClasses());
            request.getRequestDispatcher("/admin/students/form.jsp").forward(request, response);
            return;
        }

        // Kiểm tra username (dùng mã SV làm username)
        if (userDAO.getByUsername(studentCode) != null) {
            request.setAttribute("errorMessage", "Tên đăng nhập đã tồn tại!");
            request.setAttribute("student", createUserFromParams(request));
            request.setAttribute("isEdit", false);
            request.setAttribute("classList", classDAO.getActiveClasses());
            request.getRequestDispatcher("/admin/students/form.jsp").forward(request, response);
            return;
        }

        User student = new User();
        student.setStudentCode(studentCode);
        student.setUsername(studentCode); // Username = Mã SV
        student.setPassword(studentCode); // Mật khẩu mặc định = Mã SV
        student.setFullName(fullName);
        student.setEmail(email);
        student.setPhone(phone);
        student.setRole("STUDENT");
        student.setStatus("ACTIVE");
        if (classIdStr != null && !classIdStr.isEmpty()) {
            student.setClassId(Integer.parseInt(classIdStr));
        }

        if (userDAO.create(student) > 0) {
            request.getSession().setAttribute("successMessage",
                    "Thêm sinh viên thành công! Tài khoản: " + studentCode + " / Mật khẩu: " + studentCode);
        } else {
            request.getSession().setAttribute("errorMessage", "Thêm sinh viên thất bại!");
        }

        response.sendRedirect(request.getContextPath() + "/admin/students");
    }

    private void updateStudent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("userId"));
        String studentCode = request.getParameter("studentCode").trim().toUpperCase();
        String fullName = request.getParameter("fullName").trim();
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String classIdStr = request.getParameter("classId");
        String status = request.getParameter("status");

        // Kiểm tra mã SV đã tồn tại (với user khác)
        User existing = userDAO.getByStudentCode(studentCode);
        if (existing != null && existing.getUserId() != id) {
            request.setAttribute("errorMessage", "Mã sinh viên đã tồn tại!");
            request.setAttribute("student", createUserFromParams(request));
            request.setAttribute("isEdit", true);
            request.setAttribute("classList", classDAO.getActiveClasses());
            request.getRequestDispatcher("/admin/students/form.jsp").forward(request, response);
            return;
        }

        User student = new User();
        student.setUserId(id);
        student.setStudentCode(studentCode);
        student.setFullName(fullName);
        student.setEmail(email);
        student.setPhone(phone);
        student.setStatus(status);
        if (classIdStr != null && !classIdStr.isEmpty()) {
            student.setClassId(Integer.parseInt(classIdStr));
        }

        if (userDAO.update(student)) {
            request.getSession().setAttribute("successMessage", "Cập nhật sinh viên thành công!");
        } else {
            request.getSession().setAttribute("errorMessage", "Cập nhật sinh viên thất bại!");
        }

        response.sendRedirect(request.getContextPath() + "/admin/students");
    }

    private void deleteStudent(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        if (userDAO.delete(id)) {
            request.getSession().setAttribute("successMessage", "Xóa sinh viên thành công!");
        } else {
            request.getSession().setAttribute("errorMessage", "Xóa sinh viên thất bại!");
        }
        response.sendRedirect(request.getContextPath() + "/admin/students");
    }

    private void banStudent(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        if (userDAO.updateStatus(id, "BANNED")) {
            request.getSession().setAttribute("successMessage", "Đã khóa tài khoản sinh viên!");
        }
        response.sendRedirect(request.getContextPath() + "/admin/students");
    }

    private void unbanStudent(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        if (userDAO.updateStatus(id, "ACTIVE")) {
            request.getSession().setAttribute("successMessage", "Đã mở khóa tài khoản sinh viên!");
        }
        response.sendRedirect(request.getContextPath() + "/admin/students");
    }

    private void resetPassword(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        User student = userDAO.getById(id);
        if (student != null) {
            // Reset về mã SV
            if (userDAO.changePassword(id, student.getStudentCode())) {
                request.getSession().setAttribute("successMessage",
                        "Đã reset mật khẩu về mã sinh viên: " + student.getStudentCode());
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/students");
    }

    private User createUserFromParams(HttpServletRequest request) {
        User u = new User();
        String idStr = request.getParameter("userId");
        if (idStr != null && !idStr.isEmpty()) {
            u.setUserId(Integer.parseInt(idStr));
        }
        u.setStudentCode(request.getParameter("studentCode"));
        u.setFullName(request.getParameter("fullName"));
        u.setEmail(request.getParameter("email"));
        u.setPhone(request.getParameter("phone"));
        String classIdStr = request.getParameter("classId");
        if (classIdStr != null && !classIdStr.isEmpty()) {
            u.setClassId(Integer.parseInt(classIdStr));
        }
        u.setStatus(request.getParameter("status"));
        return u;
    }
}
