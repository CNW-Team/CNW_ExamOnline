package com.exam.controller;

import com.exam.dao.ExamDAO;
import com.exam.dao.SubjectDAO;
import com.exam.dao.ClassDAO;
import com.exam.dao.ResultDAO;
import com.exam.model.Exam;
import com.exam.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.exam.dao.QuestionDAO;
import com.exam.dao.StudentAnswerDAO;
import com.exam.model.Result;
import com.exam.model.Question;
import java.util.Map;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/admin/exams")
public class ExamServlet extends HttpServlet {
    private ExamDAO examDAO = new ExamDAO();
    private SubjectDAO subjectDAO = new SubjectDAO();
    private ClassDAO classDAO = new ClassDAO();

    private ResultDAO resultDAO = new ResultDAO();
    private QuestionDAO questionDAO = new QuestionDAO();
    private StudentAnswerDAO studentAnswerDAO = new StudentAnswerDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null)
            action = "list";

        switch (action) {
            case "new":
                showForm(request, response, null);
                break;
            case "edit":
                int editId = Integer.parseInt(request.getParameter("id"));
                showForm(request, response, examDAO.getById(editId));
                break;
            case "view":
                viewExamDetail(request, response);
                break;
            case "delete":
                int deleteId = Integer.parseInt(request.getParameter("id"));
                examDAO.delete(deleteId);
                request.getSession().setAttribute("successMessage", "Đã xóa đề thi!");
                response.sendRedirect(request.getContextPath() + "/admin/exams");
                break;
            case "publish":
                examDAO.updateStatus(Integer.parseInt(request.getParameter("id")), "PUBLISHED");
                request.getSession().setAttribute("successMessage", "Đã công bố đề thi!");
                response.sendRedirect(request.getContextPath() + "/admin/exams");
                break;
            case "close":
                examDAO.updateStatus(Integer.parseInt(request.getParameter("id")), "CLOSED");
                request.getSession().setAttribute("successMessage", "Đã đóng đề thi!");
                response.sendRedirect(request.getContextPath() + "/admin/exams");
                break;
            case "results":
                showExamResults(request, response);
                break;
            case "result-detail":
                showResultDetail(request, response);
                break;
            default:
                listExams(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("create".equals(action) || "update".equals(action)) {
            Exam e = new Exam();
            if ("update".equals(action)) {
                e.setExamId(Integer.parseInt(request.getParameter("examId")));
            }
            e.setExamCode(request.getParameter("examCode").toUpperCase());
            e.setTitle(request.getParameter("title"));
            e.setSubjectId(Integer.parseInt(request.getParameter("subjectId")));
            e.setDescription(request.getParameter("description"));
            e.setInstructions(request.getParameter("instructions"));
            e.setDuration(Integer.parseInt(request.getParameter("duration")));

            String totalQ = request.getParameter("totalQuestions");
            e.setTotalQuestions(totalQ != null && !totalQ.isEmpty() ? Integer.parseInt(totalQ) : 0);
            String totalP = request.getParameter("totalPoints");
            e.setTotalPoints(totalP != null && !totalP.isEmpty() ? Float.parseFloat(totalP) : 10.0f);
            String passS = request.getParameter("passScore");
            e.setPassScore(passS != null && !passS.isEmpty() ? Float.parseFloat(passS) : 5.0f);
            String maxA = request.getParameter("maxAttempts");
            e.setMaxAttempts(maxA != null && !maxA.isEmpty() ? Integer.parseInt(maxA) : 1);
            e.setPassword(request.getParameter("password"));

            // Parse datetime with null checks
            try {
                String startTime = request.getParameter("startTime");
                String endTime = request.getParameter("endTime");
                if (startTime != null && !startTime.isEmpty()) {
                    e.setStartTime(Timestamp.valueOf(startTime.replace("T", " ") + ":00"));
                }
                if (endTime != null && !endTime.isEmpty()) {
                    e.setEndTime(Timestamp.valueOf(endTime.replace("T", " ") + ":00"));
                }
            } catch (Exception ex) {
                ex.printStackTrace();
                // If date parsing fails, continue without dates
            }

            e.setShuffleQuestions("on".equals(request.getParameter("shuffleQuestions")));
            e.setShuffleAnswers("on".equals(request.getParameter("shuffleAnswers")));
            e.setShowResultImmediately("on".equals(request.getParameter("showResultImmediately")));
            e.setShowCorrectAnswers("on".equals(request.getParameter("showCorrectAnswers")));
            e.setAllowReview("on".equals(request.getParameter("allowReview")));
            e.setStatus(request.getParameter("status") != null ? request.getParameter("status") : "DRAFT");

            User user = (User) request.getSession().getAttribute("currentUser");
            e.setCreatedBy(user.getUserId());

            try {
                int examId;
                if ("create".equals(action)) {
                    examId = examDAO.create(e);
                    request.getSession().setAttribute("successMessage", "Thêm đề thi thành công!");
                } else {
                    examId = e.getExamId();
                    examDAO.update(e);
                    request.getSession().setAttribute("successMessage", "Cập nhật đề thi thành công!");
                }

                // Save class assignments
                String[] classIds = request.getParameterValues("classIds");
                List<Integer> classIdList = new ArrayList<>();
                if (classIds != null) {
                    for (String id : classIds) {
                        classIdList.add(Integer.parseInt(id));
                    }
                }
                examDAO.saveExamClasses(examId, classIdList);

                // Save question assignments
                String[] questionIds = request.getParameterValues("questionIds");
                List<Integer> questionIdList = new ArrayList<>();
                if (questionIds != null) {
                    for (String id : questionIds) {
                        questionIdList.add(Integer.parseInt(id));
                    }
                }
                examDAO.saveExamQuestions(examId, questionIdList);

                response.sendRedirect(request.getContextPath() + "/admin/exams");
            } catch (Exception ex) {
                ex.printStackTrace();
                request.getSession().setAttribute("errorMessage", "Lỗi: " + ex.getMessage());
                response.sendRedirect(request.getContextPath() + "/admin/exams?action=new");
            }
        }
    }

    private void listExams(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        String subjectIdStr = request.getParameter("subjectId");
        String status = request.getParameter("status");

        Integer subjectId = subjectIdStr != null && !subjectIdStr.isEmpty() ? Integer.parseInt(subjectIdStr) : null;

        List<Exam> exams;
        if (keyword != null || subjectId != null || status != null) {
            exams = examDAO.searchExams(keyword, subjectId, status);
        } else {
            exams = examDAO.getAllExams();
        }

        request.setAttribute("exams", exams);
        request.setAttribute("subjects", subjectDAO.getAllSubjects());

        request.getRequestDispatcher("/admin/exams/list.jsp").forward(request, response);
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, Exam exam)
            throws ServletException, IOException {
        request.setAttribute("exam", exam);
        request.setAttribute("subjects", subjectDAO.getAllSubjects());
        request.setAttribute("classes", classDAO.getActiveClasses());

        // Nếu đang edit
        if (exam != null) {
            request.setAttribute("assignedClasses", examDAO.getExamClasses(exam.getExamId()));

            // Fetch and set selected questions for the form
            List<Integer> questionIds = examDAO.getExamQuestionIds(exam.getExamId());
            if (!questionIds.isEmpty()) {
                com.exam.dao.QuestionDAO questionDAO = new com.exam.dao.QuestionDAO();
                List<com.exam.model.Question> questions = questionDAO.getQuestionsByIds(questionIds);
                request.setAttribute("examQuestions", questions);
            }
            request.setAttribute("isEdit", true);
            // Sử dụng form.jsp cho cả việc sửa đề thi để đồng bộ giao diện
            request.getRequestDispatcher("/admin/exams/form.jsp").forward(request, response);
        } else {
            // Sử dụng form.jsp cho việc tạo mới
            request.setAttribute("isEdit", false);
            request.getRequestDispatcher("/admin/exams/form.jsp").forward(request, response);
        }
    }

    private void viewExamDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int examId = Integer.parseInt(request.getParameter("id"));
        Exam exam = examDAO.getById(examId);

        if (exam == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy đề thi!");
            response.sendRedirect(request.getContextPath() + "/admin/exams");
            return;
        }

        // Get questions assigned to this exam
        List<Integer> questionIds = examDAO.getExamQuestionIds(examId);
        List<com.exam.model.Question> questions = new ArrayList<>();

        if (!questionIds.isEmpty()) {
            com.exam.dao.QuestionDAO questionDAO = new com.exam.dao.QuestionDAO();
            questions = questionDAO.getQuestionsByIds(questionIds);
        }

        request.setAttribute("exam", exam);
        request.setAttribute("questions", questions);
        request.getRequestDispatcher("/admin/exams/view.jsp").forward(request, response);
    }

    private void showExamResults(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int examId = Integer.parseInt(request.getParameter("id"));
        Exam exam = examDAO.getById(examId);

        if (exam == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy đề thi!");
            response.sendRedirect(request.getContextPath() + "/admin/exams");
            return;
        }

        // Get all results for this exam
        List<com.exam.model.Result> results = resultDAO.getResultsByExam(examId);

        // Calculate statistics
        int totalAttempts = results.size();
        int passedCount = 0;
        float totalScore = 0;
        for (com.exam.model.Result r : results) {
            if (r.isPassed())
                passedCount++;
            totalScore += r.getScore();
        }
        float avgScore = totalAttempts > 0 ? totalScore / totalAttempts : 0;

        request.setAttribute("exam", exam);
        request.setAttribute("results", results);
        request.setAttribute("totalAttempts", totalAttempts);
        request.setAttribute("passedCount", passedCount);
        request.setAttribute("avgScore", avgScore);
        request.getRequestDispatcher("/admin/exams/results.jsp").forward(request, response);

    }

    private void showResultDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String rIdStr = request.getParameter("resultId");
        if (rIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/admin/exams");
            return;
        }
        int resultId = Integer.parseInt(rIdStr);
        Result result = resultDAO.getById(resultId);

        if (result == null) {
            response.sendRedirect(request.getContextPath() + "/admin/exams");
            return;
        }

        Exam exam = examDAO.getById(result.getExamId());

        // Load questions
    List<Question> questions = questionDAO.getQuestionsByExamId(exam.getExamId());

        // Load saved answers
        Map<Integer, List<Integer>> savedAnswers = studentAnswerDAO.getStudentAnswers(resultId);

        request.setAttribute("result", result);
        request.setAttribute("exam", exam);
        request.setAttribute("questions", questions);
        request.setAttribute("savedAnswers", savedAnswers);

        request.getRequestDispatcher("/admin/exams/result-detail.jsp").forward(request, response);
    }
}
