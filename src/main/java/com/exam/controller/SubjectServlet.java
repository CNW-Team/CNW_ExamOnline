package com.exam.controller;

import com.exam.dao.SubjectDAO;
import com.exam.model.Subject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * Servlet xử lý quản lý môn học
 */
@WebServlet("/admin/subjects")
public class SubjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private SubjectDAO subjectDAO;
    private com.exam.dao.QuestionGroupDAO questionGroupDAO;
    
    @Override
    public void init() throws ServletException {
        subjectDAO = new SubjectDAO();
        questionGroupDAO = new com.exam.dao.QuestionGroupDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Kiểm tra đăng nhập
        if (request.getSession().getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if (action == null) {
            action = "list";
        }
        
        switch (action) {
            case "new":
                showNewForm(request, response);
                break;
            case "edit":
                showEditForm(request, response);
                break;
            case "delete":
                deleteSubject(request, response);
                break;
            case "list":
            default:
                listSubjects(request, response);
                break;
            case "detail":
                showDetail(request, response);
                break;
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        
        // Kiểm tra đăng nhập
        if (request.getSession().getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("create".equals(action)) {
            createSubject(request, response);
        } else if ("update".equals(action)) {
            updateSubject(request, response);
        }
    }
    
    /**
     * Hiển thị danh sách môn học
     */
    private void listSubjects(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String keyword = request.getParameter("keyword");
        List<Subject> list;
        
        if (keyword != null && !keyword.trim().isEmpty()) {
            list = subjectDAO.search(keyword.trim());
            request.setAttribute("keyword", keyword);
        } else {
            list = subjectDAO.getAllSubjects();
        }
        
        request.setAttribute("subjects", list);
        request.getRequestDispatcher("/admin/subjects/list.jsp").forward(request, response);
    }
    
    /**
     * Hiển thị form thêm mới
     */
    private void showNewForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setAttribute("subject", new Subject());
        request.setAttribute("isEdit", false);
        request.getRequestDispatcher("/admin/subjects/form.jsp").forward(request, response);
    }
    
    /**
     * Hiển thị form sửa
     */
    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int id = Integer.parseInt(request.getParameter("id"));
        Subject subject = subjectDAO.getById(id);
        
        if (subject == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy môn học!");
            response.sendRedirect(request.getContextPath() + "/admin/subjects");
            return;
        }
        
        request.setAttribute("subject", subject);
        request.setAttribute("isEdit", true);
        request.getRequestDispatcher("/admin/subjects/form.jsp").forward(request, response);
    }
    
    /**
     * Thêm môn học mới
     */
    private void createSubject(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String subjectCode = request.getParameter("subjectCode").trim().toUpperCase();
        String subjectName = request.getParameter("subjectName").trim();
        String description = request.getParameter("description");
        String status = request.getParameter("status");
        
        // Kiểm tra mã môn đã tồn tại
        if (subjectDAO.getByCode(subjectCode) != null) {
            request.setAttribute("errorMessage", "Mã môn học đã tồn tại!");
            request.setAttribute("subject", createSubjectFromParams(request));
            request.setAttribute("isEdit", false);
            request.getRequestDispatcher("/admin/subjects/form.jsp").forward(request, response);
            return;
        }
        
        Subject subject = new Subject();
        subject.setSubjectCode(subjectCode);
        subject.setSubjectName(subjectName);
        subject.setDescription(description);
        subject.setStatus(status != null ? status : "ACTIVE");
        
        int newId = subjectDAO.create(subject);
        
        if (newId > 0) {
            request.getSession().setAttribute("successMessage", "Thêm môn học thành công!");
        } else {
            request.getSession().setAttribute("errorMessage", "Thêm môn học thất bại!");
        }
        
        response.sendRedirect(request.getContextPath() + "/admin/subjects");
    }
    
    /**
     * Cập nhật môn học
     */
    private void updateSubject(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int id = Integer.parseInt(request.getParameter("subjectId"));
        String subjectCode = request.getParameter("subjectCode").trim().toUpperCase();
        String subjectName = request.getParameter("subjectName").trim();
        String description = request.getParameter("description");
        String status = request.getParameter("status");
        
        // Kiểm tra mã môn đã tồn tại (với môn khác)
        Subject existing = subjectDAO.getByCode(subjectCode);
        if (existing != null && existing.getSubjectId() != id) {
            request.setAttribute("errorMessage", "Mã môn học đã tồn tại!");
            request.setAttribute("subject", createSubjectFromParams(request));
            request.setAttribute("isEdit", true);
            request.getRequestDispatcher("/admin/subjects/form.jsp").forward(request, response);
            return;
        }
        
        Subject subject = new Subject();
        subject.setSubjectId(id);
        subject.setSubjectCode(subjectCode);
        subject.setSubjectName(subjectName);
        subject.setDescription(description);
        subject.setStatus(status);
        
        if (subjectDAO.update(subject)) {
            request.getSession().setAttribute("successMessage", "Cập nhật môn học thành công!");
        } else {
            request.getSession().setAttribute("errorMessage", "Cập nhật môn học thất bại!");
        }
        
        response.sendRedirect(request.getContextPath() + "/admin/subjects");
    }
    
    /**
     * Xóa môn học (soft delete)
     */
    private void deleteSubject(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int id = Integer.parseInt(request.getParameter("id"));
        
        // Kiểm tra có câu hỏi thuộc môn này không
        int questionCount = subjectDAO.countQuestions(id);
        if (questionCount > 0) {
            request.getSession().setAttribute("errorMessage", 
                "Không thể xóa! Môn học này có " + questionCount + " câu hỏi.");
        } else {
            if (subjectDAO.delete(id)) {
                request.getSession().setAttribute("successMessage", "Xóa môn học thành công!");
            } else {
                request.getSession().setAttribute("errorMessage", "Xóa môn học thất bại!");
            }
        }
        
        response.sendRedirect(request.getContextPath() + "/admin/subjects");
    }
    
    /**
     * Helper: Tạo Subject từ request params (để hiển thị lại khi có lỗi)
     */
    private Subject createSubjectFromParams(HttpServletRequest request) {
        Subject s = new Subject();
        String idStr = request.getParameter("subjectId");
        if (idStr != null && !idStr.isEmpty()) {
            s.setSubjectId(Integer.parseInt(idStr));
        }
        s.setSubjectCode(request.getParameter("subjectCode"));
        s.setSubjectName(request.getParameter("subjectName"));
        s.setDescription(request.getParameter("description"));
        s.setStatus(request.getParameter("status"));
        return s;
    }

    private void showDetail(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Subject subject = subjectDAO.getById(id);
        
        if (subject == null) {
            response.sendRedirect(request.getContextPath() + "/admin/subjects");
            return;
        }

        // Get Question Groups for this subject
        List<com.exam.model.QuestionGroup> groups = questionGroupDAO.getGroupsBySubject(id);
        
        request.setAttribute("subject", subject);
        request.setAttribute("groups", groups);
        request.getRequestDispatcher("/admin/subjects/detail.jsp").forward(request, response);
    }
}