package com.exam.controller;

import com.exam.dao.QuestionGroupDAO;
import com.exam.model.QuestionGroup;
import com.exam.model.User;
import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/admin/question-groups")
public class QuestionGroupServlet extends HttpServlet {
    private QuestionGroupDAO questionGroupDAO;
    private com.exam.dao.SubjectDAO subjectDAO;
    private com.exam.dao.QuestionDAO questionDAO;

    @Override
    public void init() throws ServletException {
        questionGroupDAO = new QuestionGroupDAO();
        subjectDAO = new com.exam.dao.SubjectDAO();
        questionDAO = new com.exam.dao.QuestionDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        if (request.getSession().getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "list";

        switch (action) {
            case "new":
                showNewForm(request, response);
                break;
            case "edit":
                showEditForm(request, response);
                break;
            case "detail":
                showDetail(request, response);
                break;
            case "list":
            default:
                listGroups(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Check if AJAX request (JSON) or Form submit
        String contentType = request.getContentType();
        if ("create_group_ajax".equals(request.getParameter("action"))) {
            handleAjaxCreate(request, response);
            return;
        }

        request.setCharacterEncoding("UTF-8");
        if (request.getSession().getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("create".equals(action)) {
            createGroup(request, response);
        } else if ("update".equals(action)) {
            updateGroup(request, response);
        } else {
            listGroups(request, response);
        }
    }

    private void listGroups(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int subjectId = 0;
        try {
            subjectId = Integer.parseInt(request.getParameter("subjectId"));
        } catch (NumberFormatException e) { }

        // Get all subjects for filter dropdown
        request.setAttribute("subjects", subjectDAO.getAllSubjects());

        java.util.List<QuestionGroup> groups;
        if (subjectId > 0) {
            groups = questionGroupDAO.getGroupsBySubject(subjectId);
            request.setAttribute("selectedSubjectId", subjectId);
        } else {
            groups = questionGroupDAO.getAllGroups();
        }
        request.setAttribute("groups", groups);

        request.getRequestDispatcher("/admin/question-groups/list.jsp").forward(request, response);
    }

    private void showNewForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setAttribute("subjects", subjectDAO.getAllSubjects());
        request.getRequestDispatcher("/admin/question-groups/form.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        QuestionGroup group = questionGroupDAO.getById(id);
        request.setAttribute("group", group);
        request.setAttribute("subjects", subjectDAO.getAllSubjects());
        request.setAttribute("isEdit", true);
        request.getRequestDispatcher("/admin/question-groups/form.jsp").forward(request, response);
    }

    private void showDetail(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        QuestionGroup group = questionGroupDAO.getById(id);
        
        if (group != null) {
            java.util.List<com.exam.model.Question> questions = questionDAO.getQuestionsByGroupId(id);
            request.setAttribute("group", group);
            request.setAttribute("questions", questions);
            request.getRequestDispatcher("/admin/question-groups/detail.jsp").forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/question-groups");
        }
    }

    private void createGroup(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            User currentUser = (User) request.getSession().getAttribute("currentUser");
            QuestionGroup g = new QuestionGroup();
            g.setTitle(request.getParameter("title"));
            g.setSubjectId(Integer.parseInt(request.getParameter("subjectId")));
            g.setContentText(request.getParameter("description"));
            g.setCreatedBy(currentUser.getUserId());

            int newId = questionGroupDAO.create(g);
            if (newId > 0) {
                request.getSession().setAttribute("successMessage", "Tạo bộ câu hỏi thành công!");
                response.sendRedirect(request.getContextPath() + "/admin/question-groups?action=detail&id=" + newId);
            } else {
                request.getSession().setAttribute("errorMessage", "Tạo thất bại!");
                response.sendRedirect(request.getContextPath() + "/admin/question-groups?action=new");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/question-groups?action=new");
        }
    }

    private void updateGroup(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            QuestionGroup g = new QuestionGroup();
            g.setGroupId(Integer.parseInt(request.getParameter("groupId")));
            g.setTitle(request.getParameter("title"));
            g.setContentText(request.getParameter("description"));
            
            if (questionGroupDAO.update(g)) {
                request.getSession().setAttribute("successMessage", "Cập nhật thành công!");
                response.sendRedirect(request.getContextPath() + "/admin/question-groups?action=detail&id=" + g.getGroupId());
            } else {
                request.getSession().setAttribute("errorMessage", "Cập nhật thất bại!");
                 response.sendRedirect(request.getContextPath() + "/admin/question-groups?action=edit&id=" + g.getGroupId());
            }
        } catch (Exception e) {
             e.printStackTrace();
             response.sendRedirect(request.getContextPath() + "/admin/question-groups");
        }
    }

    private void handleAjaxCreate(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Gson gson = new Gson();
        Map<String, Object> result = new HashMap<>();

        try {
            User currentUser = (User) request.getSession().getAttribute("currentUser");
            if (currentUser == null) {
                result.put("status", "error");
                result.put("message", "Vui lòng đăng nhập");
                out.print(gson.toJson(result));
                return;
            }

            int subjectId = Integer.parseInt(request.getParameter("subjectId"));
            String title = request.getParameter("title");
            String description = request.getParameter("description");

            QuestionGroup group = new QuestionGroup();
            group.setSubjectId(subjectId);
            group.setTitle(title);
            group.setContentText(description); 
            group.setCreatedBy(currentUser.getUserId());

            int newId = questionGroupDAO.create(group);
            if (newId > 0) {
                result.put("status", "success");
                result.put("group", Map.of("id", newId, "title", title));
            } else {
                result.put("status", "error");
                result.put("message", "Lỗi DB khi tạo group");
            }

        } catch (Exception e) {
            e.printStackTrace();
            result.put("status", "error");
            result.put("message", e.getMessage());
        }

        out.print(gson.toJson(result));
        out.flush();
    }
}
