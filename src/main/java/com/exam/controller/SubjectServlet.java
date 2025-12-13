package com.exam.controller;

import com.exam.dao.SubjectDAO;
import com.exam.model.Subject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/subjects")
public class SubjectServlet extends HttpServlet {
    
   @Override
protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
        throws ServletException, IOException {  // <--- THÊM ĐOẠN NÀY
    
    SubjectDAO dao = new SubjectDAO();
    List<Subject> list = dao.getAllSubjects();
    
    req.setAttribute("listS", list);
    
    // Không cần try-catch ở đây
    req.getRequestDispatcher("subject-list.jsp").forward(req, resp);
}
}