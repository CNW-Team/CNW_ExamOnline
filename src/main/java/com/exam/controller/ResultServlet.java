package com.exam.controller;

import com.exam.dao.ResultDAO;
import com.exam.dao.ExamDAO;
import com.exam.dao.ClassDAO;
import com.exam.model.Result;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/results")
public class ResultServlet extends HttpServlet {
    private ResultDAO resultDAO = new ResultDAO();
    private ExamDAO examDAO = new ExamDAO();
    private ClassDAO classDAO = new ClassDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "list";
        
        switch (action) {
            case "view":
                int viewId = Integer.parseInt(request.getParameter("id"));
                Result result = resultDAO.getById(viewId);
                request.setAttribute("result", result);
                request.getRequestDispatcher("/admin/results/view.jsp").forward(request, response);
                break;
            case "delete":
                int deleteId = Integer.parseInt(request.getParameter("id"));
                resultDAO.delete(deleteId);
                request.getSession().setAttribute("successMessage", "Đã xóa kết quả thi!");
                response.sendRedirect(request.getContextPath() + "/admin/results");
                break;
            case "byExam":
                int examId = Integer.parseInt(request.getParameter("examId"));
                request.setAttribute("results", resultDAO.getResultsByExam(examId));
                request.setAttribute("exam", examDAO.getById(examId));
                request.setAttribute("exams", examDAO.getAllExams());
                request.setAttribute("classes", classDAO.getActiveClasses());
                request.getRequestDispatcher("/admin/results/list.jsp").forward(request, response);
                break;
            default:
                listResults(request, response);
        }
    }
    
    private void listResults(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String examIdStr = request.getParameter("examId");
        String classIdStr = request.getParameter("classId");
        String status = request.getParameter("status");
        
        Integer examId = examIdStr != null && !examIdStr.isEmpty() ? Integer.parseInt(examIdStr) : null;
        Integer classId = classIdStr != null && !classIdStr.isEmpty() ? Integer.parseInt(classIdStr) : null;
        
        List<Result> results;
        if (examId != null || classId != null || status != null) {
            results = resultDAO.searchResults(examId, classId, status);
        } else {
            results = resultDAO.getAllResults();
        }
        
        request.setAttribute("results", results);
        request.setAttribute("exams", examDAO.getAllExams());
        request.setAttribute("classes", classDAO.getActiveClasses());
        
        request.getRequestDispatcher("/admin/results/list.jsp").forward(request, response);
    }
}
