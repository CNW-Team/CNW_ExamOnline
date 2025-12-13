package com.exam.controller;

import com.exam.dao.QuestionDAO;
import com.exam.dao.SubjectDAO;
import com.exam.model.Answer;
import com.exam.model.Question;
import com.exam.model.Subject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * Servlet xử lý quản lý câu hỏi với hỗ trợ upload file
 */
@WebServlet("/admin/questions")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, // 1 MB
        maxFileSize = 1024 * 1024 * 10, // 10 MB
        maxRequestSize = 1024 * 1024 * 50 // 50 MB
)
public class QuestionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private QuestionDAO questionDAO;
    private SubjectDAO subjectDAO;
    private static final String UPLOAD_DIR = "uploads";

    @Override
    public void init() throws ServletException {
        questionDAO = new QuestionDAO();
        subjectDAO = new SubjectDAO();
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

        List<Question> questions;
        int subjectId = 0;

        if (subjectIdStr != null && !subjectIdStr.isEmpty()) {
            subjectId = Integer.parseInt(subjectIdStr);
        }

        if ((keyword != null && !keyword.isEmpty()) || subjectId > 0 ||
                (level != null && !level.isEmpty()) || (status != null && !status.isEmpty())) {
            questions = questionDAO.searchQuestions(keyword, subjectId, level, status);
        } else {
            questions = questionDAO.getAllQuestions();
        }

        List<Subject> subjects = subjectDAO.getAllSubjects();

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

        request.setAttribute("subjects", subjects);
        request.setAttribute("isEdit", false);

        if (subjectIdStr != null && !subjectIdStr.isEmpty()) {
            request.setAttribute("selectedSubjectId", Integer.parseInt(subjectIdStr));
        }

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

        request.setAttribute("question", question);
        request.setAttribute("subjects", subjects);
        request.setAttribute("isEdit", true);

        request.getRequestDispatcher("/admin/questions/form.jsp").forward(request, response);
    }

    private void createQuestion(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            Question question = buildQuestionFromRequest(request);

            // Handle file uploads
            handleFileUploads(request, question);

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
                    response.sendRedirect(
                            request.getContextPath() + "/admin/questions?subjectId=" + question.getSubjectId());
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

            // Handle file uploads
            handleFileUploads(request, question);

            // Keep existing media if no new upload
            if (question.getMediaUrl() == null || question.getMediaUrl().isEmpty()) {
                String existingMedia = request.getParameter("existingMediaUrl");
                if (existingMedia != null && !existingMedia.isEmpty()) {
                    question.setMediaUrl(existingMedia);
                }
            }

            if (questionDAO.update(question)) {
                // Update answers
                List<Answer> answers = buildAnswersFromRequest(request);
                questionDAO.saveAnswers(questionId, answers);

                request.getSession().setAttribute("successMessage", "Cập nhật câu hỏi thành công!");
            } else {
                request.getSession().setAttribute("errorMessage", "Cập nhật câu hỏi thất bại!");
            }

            response.sendRedirect(request.getContextPath() + "/admin/questions?subjectId=" + question.getSubjectId());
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

        String[] contents = request.getParameterValues("answerContent[]");
        String[] corrects = request.getParameterValues("answerCorrect[]");

        if (contents != null) {
            for (int i = 0; i < contents.length; i++) {
                if (contents[i] != null && !contents[i].trim().isEmpty()) {
                    Answer ans = new Answer();
                    ans.setContent(contents[i].trim());
                    ans.setCorrect(corrects != null && i < corrects.length && "1".equals(corrects[i]));
                    ans.setAnswerOrder(i + 1);
                    answers.add(ans);
                }
            }
        }

        return answers;
    }

    private void handleFileUploads(HttpServletRequest request, Question question) throws IOException, ServletException {
        // Get upload directory
        String uploadPath = request.getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        // Handle image upload
        Part imagePart = request.getPart("imageFile");
        if (imagePart != null && imagePart.getSize() > 0) {
            String fileName = saveUploadedFile(imagePart, uploadPath, "img");
            question.setMediaUrl("/" + UPLOAD_DIR + "/" + fileName);
            question.setMediaType("IMAGE");
        }

        // Handle audio upload
        Part audioPart = request.getPart("audioFile");
        if (audioPart != null && audioPart.getSize() > 0) {
            String fileName = saveUploadedFile(audioPart, uploadPath, "audio");
            question.setMediaUrl("/" + UPLOAD_DIR + "/" + fileName);
            question.setMediaType("AUDIO");
        }
    }

    private String saveUploadedFile(Part part, String uploadPath, String prefix) throws IOException {
        String originalName = getFileName(part);
        String extension = "";
        int dotIndex = originalName.lastIndexOf('.');
        if (dotIndex > 0) {
            extension = originalName.substring(dotIndex);
        }

        String fileName = prefix + "_" + UUID.randomUUID().toString().substring(0, 8) + extension;
        Path filePath = Paths.get(uploadPath, fileName);
        Files.copy(part.getInputStream(), filePath);

        return fileName;
    }

    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        for (String token : contentDisp.split(";")) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf('=') + 2, token.length() - 1);
            }
        }
        return "file";
    }
}
