package com.exam.controller;

import com.exam.dao.QuestionDAO;
import com.exam.dao.SubjectDAO;
import com.exam.model.Answer;
import com.exam.model.Question;
import com.exam.model.Subject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * Servlet xử lý quản lý câu hỏi với hỗ trợ upload file
 */
@WebServlet("/admin/questions")
public class QuestionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private QuestionDAO questionDAO;
    private SubjectDAO subjectDAO;
    private com.exam.dao.QuestionGroupDAO questionGroupDAO;

    @Override
    public void init() throws ServletException {
        questionDAO = new QuestionDAO();
        subjectDAO = new SubjectDAO();
        questionGroupDAO = new com.exam.dao.QuestionGroupDAO();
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
                deleteQuestion(request, response);
                break;
            case "getBySubject":
                getQuestionsBySubject(request, response);
                break;
            case "list":
            default:
                listQuestions(request, response);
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
            createQuestion(request, response);
        } else if ("update".equals(action)) {
            updateQuestion(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/questions");
        }
    }

    private void listQuestions(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        String subjectIdStr = request.getParameter("subjectId");
        String level = request.getParameter("level");
        String status = request.getParameter("status");

        int subjectId = 0;
        if (subjectIdStr != null && !subjectIdStr.isEmpty()) {
            subjectId = Integer.parseInt(subjectIdStr);
        }

        // LOGIC MỚI: Nếu không chọn môn và không tìm kiếm -> Hiện trang danh sách các
        // môn (Gallery)
        if (subjectId == 0 && (keyword == null || keyword.isEmpty())) {
            List<Subject> subjects = subjectDAO.getSubjectsWithQuestionCount();
            request.setAttribute("subjects", subjects);
            // Chuyển hướng đến trang hiển thị các thẻ môn học
            request.getRequestDispatcher("/admin/questions/index.jsp").forward(request, response);
            return;
        }

        // Nếu đã chọn môn hoặc đang tìm kiếm -> Hiện danh sách câu hỏi
        List<Question> questions;
        questions = questionDAO.searchQuestions(keyword, subjectId, level, status);

        // Lấy thông tin môn học hiện tại để hiển thị tiêu đề
        if (subjectId > 0) {
            Subject currentSubject = subjectDAO.getById(subjectId);
            request.setAttribute("currentSubject", currentSubject);
        }

        List<Subject> subjects = subjectDAO.getAllSubjects(); // Để hiển thị trong dropdown filter

        request.setAttribute("questions", questions);
        request.setAttribute("subjects", subjects);
        request.setAttribute("keyword", keyword);
        request.setAttribute("selectedSubjectId", subjectId);
        request.setAttribute("selectedLevel", level);
        request.setAttribute("selectedStatus", status);

        request.getRequestDispatcher("/admin/questions/list.jsp").forward(request, response);
    }

    private void showNewForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Subject> subjects = subjectDAO.getAllSubjects();
        String subjectIdStr = request.getParameter("subjectId");

        // Load groups if subject is selected
        if (subjectIdStr != null && !subjectIdStr.isEmpty()) {
            int subjectId = Integer.parseInt(subjectIdStr);
            List<com.exam.model.QuestionGroup> groups = questionGroupDAO.getGroupsBySubject(subjectId);
            request.setAttribute("groups", groups);
            request.setAttribute("selectedSubjectId", subjectId);
        }

        // Pass redirect param if exists
        String redirect = request.getParameter("redirect");
        if (redirect != null)
            request.setAttribute("redirect", redirect);

        request.setAttribute("subjects", subjects);

        request.getRequestDispatcher("/admin/questions/form.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        Question question = questionDAO.getById(id);

        if (question == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy câu hỏi!");
            response.sendRedirect(request.getContextPath() + "/admin/questions");
            return;
        }

        List<Subject> subjects = subjectDAO.getAllSubjects();
        // Load groups for the question's subject
        List<com.exam.model.QuestionGroup> groups = questionGroupDAO.getGroupsBySubject(question.getSubjectId());

        request.setAttribute("question", question);
        request.setAttribute("subjects", subjects);
        request.setAttribute("groups", groups);
        request.setAttribute("groups", groups);
        request.setAttribute("isEdit", true);

        // Pass redirect param if exists
        String redirect = request.getParameter("redirect");
        if (redirect != null)
            request.setAttribute("redirect", redirect);

        request.getRequestDispatcher("/admin/questions/form.jsp").forward(request, response);
    }

    private void createQuestion(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            Question question = buildQuestionFromRequest(request);

            // Set createdBy from current user
            com.exam.model.User currentUser = (com.exam.model.User) request.getSession().getAttribute("currentUser");
            if (currentUser != null) {
                question.setCreatedBy(currentUser.getUserId());
            }

            // Create question
            int questionId = questionDAO.create(question);

            if (questionId > 0) {
                // Save answers
                List<Answer> answers = buildAnswersFromRequest(request);
                questionDAO.saveAnswers(questionId, answers);

                request.getSession().setAttribute("successMessage", "Thêm câu hỏi thành công!");

                // Check if add more
                String addMore = request.getParameter("addMore");
                if ("true".equals(addMore)) {
                    response.sendRedirect(request.getContextPath() + "/admin/questions?action=new&subjectId="
                            + question.getSubjectId());
                } else {
                    // Check for redirect param
                    String redirect = request.getParameter("redirect");
                    if ("group".equals(redirect) && question.getGroupId() != null) {
                        response.sendRedirect(request.getContextPath() + "/admin/question-groups?action=detail&id="
                                + question.getGroupId());
                    } else {
                        response.sendRedirect(
                                request.getContextPath() + "/admin/questions?subjectId=" + question.getSubjectId());
                    }
                }
            } else {
                request.getSession().setAttribute("errorMessage", "Thêm câu hỏi thất bại!");
                response.sendRedirect(request.getContextPath() + "/admin/questions?action=new");
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("errorMessage", "Lỗi: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/admin/questions?action=new");
        }
    }

    private void updateQuestion(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            int questionId = Integer.parseInt(request.getParameter("questionId"));
            Question question = buildQuestionFromRequest(request);
            question.setQuestionId(questionId);

            if (questionDAO.update(question)) {
                // Update answers
                List<Answer> answers = buildAnswersFromRequest(request);
                questionDAO.saveAnswers(questionId, answers);

                request.getSession().setAttribute("successMessage", "Cập nhật câu hỏi thành công!");
            } else {
                request.getSession().setAttribute("errorMessage", "Cập nhật câu hỏi thất bại!");
            }

            // Check for redirect param
            String redirect = request.getParameter("redirect");
            if ("group".equals(redirect) && question.getGroupId() != null) {
                response.sendRedirect(
                        request.getContextPath() + "/admin/question-groups?action=detail&id=" + question.getGroupId());
            } else {
                response.sendRedirect(
                        request.getContextPath() + "/admin/questions?subjectId=" + question.getSubjectId());
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("errorMessage", "Lỗi: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/admin/questions");
        }
    }

    private void deleteQuestion(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));

        if (questionDAO.delete(id)) {
            request.getSession().setAttribute("successMessage", "Xóa câu hỏi thành công!");
        } else {
            request.getSession().setAttribute("errorMessage", "Xóa câu hỏi thất bại!");
        }

        response.sendRedirect(request.getContextPath() + "/admin/questions");
    }

    private Question buildQuestionFromRequest(HttpServletRequest request) {
        Question q = new Question();

        q.setSubjectId(Integer.parseInt(request.getParameter("subjectId")));

        // Handle Group ID (Optional)
        String groupIdStr = request.getParameter("groupId");
        if (groupIdStr != null && !groupIdStr.isEmpty()) {
            q.setGroupId(Integer.parseInt(groupIdStr));
        } else {
            q.setGroupId(null);
        }

        q.setContent(request.getParameter("content"));
        q.setQuestionType(request.getParameter("questionType"));
        q.setLevel(request.getParameter("level"));

        String points = request.getParameter("points");
        q.setPoints(points != null && !points.isEmpty() ? Double.parseDouble(points) : 1.0);

        q.setStatus(request.getParameter("status"));
        q.setTags(request.getParameter("tags"));
        q.setExplanation(request.getParameter("explanation"));

        return q;
    }

    private List<Answer> buildAnswersFromRequest(HttpServletRequest request) {
        List<Answer> answers = new ArrayList<>();

        // Read indexed answer parameters: answerContent_0, answerContent_1, etc.
        for (int i = 0; i < 20; i++) { // Max 20 answers
            String content = request.getParameter("answerContent_" + i);
            String isCorrect = request.getParameter("isCorrect_" + i);

            if (content != null && !content.trim().isEmpty()) {
                Answer ans = new Answer();
                ans.setContent(content.trim());
                ans.setCorrect("1".equals(isCorrect));
                ans.setAnswerOrder(answers.size() + 1);
                answers.add(ans);
            }
        }

        return answers;
    }

    private void getQuestionsBySubject(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String subjectIdStr = request.getParameter("subjectId");
        if (subjectIdStr == null || subjectIdStr.isEmpty()) {
            response.getWriter().write("[]");
            return;
        }

        String keyword = request.getParameter("keyword");
        String level = request.getParameter("level");

        try {
            int subjectId = Integer.parseInt(subjectIdStr);
            // Use searchQuestions to support filtering
            List<Question> questions = questionDAO.searchQuestions(keyword, subjectId, level, "ACTIVE");

            // Convert to JSON using Gson
            com.google.gson.Gson gson = new com.google.gson.Gson();
            String json = gson.toJson(questions);
            response.getWriter().write(json);
        } catch (NumberFormatException e) {
            response.getWriter().write("[]");
        }
    }
}
