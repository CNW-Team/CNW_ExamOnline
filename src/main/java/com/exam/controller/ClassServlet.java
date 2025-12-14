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
 * Servlet xử lý quản lý lớp học
 */
@WebServlet("/admin/classes")
public class ClassServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ClassDAO classDAO;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        classDAO = new ClassDAO();
        userDAO = new UserDAO();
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
            case "view":
                viewClassDetails(request, response);
                break;
            case "delete":
                deleteClass(request, response);
                break;
            case "list":
            default:
                listClasses(request, response);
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
            createClass(request, response);
        } else if ("update".equals(action)) {
            updateClass(request, response);
        }
    }

    private void listClasses(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        List<Classes> list;

        if (keyword != null && !keyword.trim().isEmpty()) {
            list = classDAO.search(keyword.trim());
            request.setAttribute("keyword", keyword);
        } else {
            list = classDAO.getAllClasses();
        }

        request.setAttribute("classes", list);
        request.getRequestDispatcher("/admin/classes/list.jsp").forward(request, response);
    }

    private void showNewForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("classObj", new Classes());
        request.setAttribute("isEdit", false);
        request.setAttribute("departments", classDAO.getDepartments());
        request.getRequestDispatcher("/admin/classes/form.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        Classes cls = classDAO.getById(id);

        if (cls == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy lớp học!");
            response.sendRedirect(request.getContextPath() + "/admin/classes");
            return;
        }

        request.setAttribute("classObj", cls);
        request.setAttribute("isEdit", true);
        request.setAttribute("departments", classDAO.getDepartments());
        request.getRequestDispatcher("/admin/classes/form.jsp").forward(request, response);
    }

    private void createClass(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String classCode = request.getParameter("classCode").trim().toUpperCase();
        String className = request.getParameter("className").trim();
        String department = request.getParameter("department");
        String courseYearStr = request.getParameter("courseYear");
        String status = request.getParameter("status");

        // Kiểm tra mã lớp đã tồn tại
        if (classDAO.getByCode(classCode) != null) {
            request.setAttribute("errorMessage", "Mã lớp đã tồn tại!");
            request.setAttribute("classObj", createClassFromParams(request));
            request.setAttribute("isEdit", false);
            request.getRequestDispatcher("/admin/classes/form.jsp").forward(request, response);
            return;
        }

        Classes cls = new Classes();
        cls.setClassCode(classCode);
        cls.setClassName(className);
        cls.setDepartment(department);
        if (courseYearStr != null && !courseYearStr.isEmpty()) {
            cls.setCourseYear(Integer.parseInt(courseYearStr));
        }
        cls.setStatus(status != null ? status : "ACTIVE");

        if (classDAO.create(cls) > 0) {
            request.getSession().setAttribute("successMessage", "Thêm lớp học thành công!");
        } else {
            request.getSession().setAttribute("errorMessage", "Thêm lớp học thất bại!");
        }

        response.sendRedirect(request.getContextPath() + "/admin/classes");
    }

    private void updateClass(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("classId"));
        String classCode = request.getParameter("classCode").trim().toUpperCase();
        String className = request.getParameter("className").trim();
        String department = request.getParameter("department");
        String courseYearStr = request.getParameter("courseYear");
        String status = request.getParameter("status");

        // Kiểm tra mã lớp đã tồn tại (với lớp khác)
        Classes existing = classDAO.getByCode(classCode);
        if (existing != null && existing.getClassId() != id) {
            request.setAttribute("errorMessage", "Mã lớp đã tồn tại!");
            request.setAttribute("classObj", createClassFromParams(request));
            request.setAttribute("isEdit", true);
            request.getRequestDispatcher("/admin/classes/form.jsp").forward(request, response);
            return;
        }

        Classes cls = new Classes();
        cls.setClassId(id);
        cls.setClassCode(classCode);
        cls.setClassName(className);
        cls.setDepartment(department);
        if (courseYearStr != null && !courseYearStr.isEmpty()) {
            cls.setCourseYear(Integer.parseInt(courseYearStr));
        }
        cls.setStatus(status);

        if (classDAO.update(cls)) {
            request.getSession().setAttribute("successMessage", "Cập nhật lớp học thành công!");
        } else {
            request.getSession().setAttribute("errorMessage", "Cập nhật lớp học thất bại!");
        }

        response.sendRedirect(request.getContextPath() + "/admin/classes?action=view&id=" + id);
    }

    private void deleteClass(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));

        int studentCount = classDAO.countStudents(id);
        if (studentCount > 0) {
            request.getSession().setAttribute("errorMessage",
                    "Không thể xóa! Lớp này có " + studentCount + " sinh viên.");
        } else {
            if (classDAO.delete(id)) {
                request.getSession().setAttribute("successMessage", "Xóa lớp học thành công!");
            } else {
                request.getSession().setAttribute("errorMessage", "Xóa lớp học thất bại!");
            }
        }

        response.sendRedirect(request.getContextPath() + "/admin/classes");
    }

    private Classes createClassFromParams(HttpServletRequest request) {
        Classes c = new Classes();
        String idStr = request.getParameter("classId");
        if (idStr != null && !idStr.isEmpty()) {
            c.setClassId(Integer.parseInt(idStr));
        }
        c.setClassCode(request.getParameter("classCode"));
        c.setClassName(request.getParameter("className"));
        c.setDepartment(request.getParameter("department"));
        String yr = request.getParameter("courseYear");
        if (yr != null && !yr.isEmpty()) {
            c.setCourseYear(Integer.parseInt(yr));
        }
        c.setStatus(request.getParameter("status"));
        return c;
    }

    private void viewClassDetails(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Classes cls = classDAO.getById(id);

        if (cls == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy lớp học!");
            response.sendRedirect(request.getContextPath() + "/admin/classes");
            return;
        }

        List<User> students = userDAO.getStudentsByClass(id);

        request.setAttribute("classObj", cls);
        request.setAttribute("students", students);
        request.getRequestDispatcher("/admin/classes/view.jsp").forward(request, response);
    }
}
