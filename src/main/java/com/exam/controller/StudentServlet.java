package com.exam.controller;

import com.exam.dao.ExamDAO;
import com.exam.dao.QuestionDAO;
import com.exam.dao.ResultDAO;
import com.exam.dao.StudentAnswerDAO;
import com.exam.model.Answer;
import com.exam.model.Exam;
import com.exam.model.Question;
import com.exam.model.Result;
import com.exam.model.StudentAnswer;
import com.exam.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * Servlet xử lý Student Portal
 */
@WebServlet("/student/*")
public class StudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ExamDAO examDAO;
    private ResultDAO resultDAO;
    private QuestionDAO questionDAO;
    private StudentAnswerDAO studentAnswerDAO;

    @Override
    public void init() throws ServletException {
        examDAO = new ExamDAO();
        resultDAO = new ResultDAO();
        questionDAO = new QuestionDAO();
        studentAnswerDAO = new StudentAnswerDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    private void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        if ("ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            return;
        }

        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            pathInfo = "/dashboard";
        }

        switch (pathInfo) {
            case "/dashboard":
                showDashboard(request, response, currentUser);
                break;
            case "/exams":
                showExamList(request, response, currentUser);
                break;
            case "/history":
                showExamHistory(request, response, currentUser);
                break;
            case "/exam/start":
                showStartPage(request, response, currentUser);
                break;
            case "/exam/begin":
                beginExam(request, response, currentUser);
                break;
            case "/exam/take":
                takeExam(request, response, currentUser);
                break;
            case "/exam/save-answer":
                saveAnswer(request, response, currentUser);
                break;
            case "/exam/submit":
                submitExam(request, response, currentUser);
                break;
            case "/result":
                showResult(request, response, currentUser);
                break;
            default:
                showDashboard(request, response, currentUser);
                break;
        }
    }

    // ... [showDashboard, showExamList, showExamHistory kept as is] ...

    private void showDashboard(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        int userId = user.getUserId();
        int classId = user.getClassId();
        List<Exam> allExams = examDAO.getExamsForStudent(classId);
        List<Exam> availableExams = new ArrayList<>();
        int openCount = 0;
        int upcomingCount = 0;
        Timestamp now = new Timestamp(System.currentTimeMillis());
        
        // Tạo map để lưu số lần đã thi của mỗi exam
        java.util.Map<Integer, Integer> examAttempts = new java.util.HashMap<>();
        
        for (Exam exam : allExams) {
            String status = getExamStatus(exam, now);
            exam.setExamStatus(status);
            
            // Đếm số lần đã thi
            int attempts = resultDAO.countAttempts(userId, exam.getExamId());
            examAttempts.put(exam.getExamId(), attempts);
            
            if ("OPEN".equals(status)) {
                // Chỉ thêm vào available nếu chưa thi hết số lần cho phép
                if (attempts < exam.getMaxAttempts()) {
                    openCount++;
                    availableExams.add(exam);
                }
            } else if ("UPCOMING".equals(status)) {
                upcomingCount++;
                availableExams.add(exam);
            }
        }
        int completedCount = resultDAO.countCompletedExams(userId);
        List<Result> examHistory = resultDAO.getResultsByUser(userId);
        request.setAttribute("availableExams", availableExams);
        request.setAttribute("examAttempts", examAttempts);
        request.setAttribute("examHistory", examHistory);
        request.setAttribute("openExams", openCount);
        request.setAttribute("upcomingExams", upcomingCount);
        request.setAttribute("completedExams", completedCount);
        request.getRequestDispatcher("/WEB-INF/student/dashboard.jsp").forward(request, response);
    }

    private void showExamList(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        int classId = user.getClassId();
        int userId = user.getUserId();
        List<Exam> exams = examDAO.getExamsForStudent(classId);
        Timestamp now = new Timestamp(System.currentTimeMillis());
        
        // Tạo map để lưu số lần đã thi của mỗi exam
        java.util.Map<Integer, Integer> examAttempts = new java.util.HashMap<>();
        
        for (Exam exam : exams) {
            exam.setExamStatus(getExamStatus(exam, now));
            // Đếm số lần đã thi
            int attempts = resultDAO.countAttempts(userId, exam.getExamId());
            examAttempts.put(exam.getExamId(), attempts);
        }
        
        request.setAttribute("exams", exams);
        request.setAttribute("examAttempts", examAttempts);
        request.getRequestDispatcher("/WEB-INF/student/exams.jsp").forward(request, response);
    }

    private void showExamHistory(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        List<Result> results = resultDAO.getResultsByUser(user.getUserId());
        request.setAttribute("results", results);
        request.getRequestDispatcher("/WEB-INF/student/history.jsp").forward(request, response);
    }

    private void showStartPage(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        String examIdStr = request.getParameter("id");
        if (examIdStr == null || examIdStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard");
            return;
        }
        int examId = Integer.parseInt(examIdStr);
        Exam exam = examDAO.getById(examId);
        if (exam == null) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard");
            return;
        }
        Timestamp now = new Timestamp(System.currentTimeMillis());
        if (!"OPEN".equals(getExamStatus(exam, now))) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard");
            return;
        }
        // Check attempts
        int attempts = resultDAO.countAttempts(user.getUserId(), examId);
        if (attempts >= exam.getMaxAttempts()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard");
            return;
        }
        // Check ongoing
        Result ongoingObs = resultDAO.getOngoingResult(user.getUserId(), examId);
        if (ongoingObs != null) {
            response.sendRedirect(request.getContextPath() + "/student/exam/take?resultId=" + ongoingObs.getResultId());
            return;
        }

        request.setAttribute("exam", exam);
        request.getRequestDispatcher("/WEB-INF/student/exam-start.jsp").forward(request, response);
    }

    private void beginExam(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        int examId = Integer.parseInt(request.getParameter("examId"));
        Exam exam = examDAO.getById(examId);

        // Double check eligibility
        if (resultDAO.countAttempts(user.getUserId(), examId) >= exam.getMaxAttempts()) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard");
            return;
        }

        // Create Result
        Result result = new Result();
        result.setExamId(examId);
        result.setUserId(user.getUserId());
        result.setTotalQuestions(exam.getTotalQuestions());
        result.setStartTime(new Timestamp(System.currentTimeMillis()));

        int resultId = resultDAO.create(result);

        // Kiểm tra xem đề thi có câu hỏi được chọn sẵn trong exam_questions không
        if (studentAnswerDAO.hasExamQuestions(examId)) {
            // Dùng câu hỏi đã được admin chọn sẵn
            studentAnswerDAO.initFromExamQuestions(resultId, examId, exam.isShuffleQuestions());
        } else {
            // Fallback: Lấy random từ Subject (cách cũ)
            studentAnswerDAO.initExamQuestions(resultId, exam.getSubjectId(), exam.getTotalQuestions());
        }

        response.sendRedirect(request.getContextPath() + "/student/exam/take?resultId=" + resultId);
    }

    private void takeExam(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        String rIdStr = request.getParameter("resultId");
        if (rIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard");
            return;
        }
        int resultId = Integer.parseInt(rIdStr);
        Result result = resultDAO.getById(resultId);

        if (result == null || result.getUserId() != user.getUserId() || !"IN_PROGRESS".equals(result.getStatus())) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard");
            return;
        }

        Exam exam = examDAO.getById(result.getExamId());

        // Check time leftover
        long now = System.currentTimeMillis();
        long start = result.getStartTime().getTime();
        long durationMs = exam.getDuration() * 60 * 1000;
        long end = start + durationMs;
        long leftover = end - now;

        if (leftover <= 0) {
            // Auto submit
            submitExam(request, response, user);
            return;
        }

        // Load questions
        List<Integer> qIds = studentAnswerDAO.getQuestionIdsForResult(resultId);
        List<Question> questions = questionDAO.getQuestionsByIds(qIds);

        // Load saved answers
        Map<Integer, List<Integer>> savedAnswers = studentAnswerDAO.getStudentAnswers(resultId);

        request.setAttribute("result", result);
        request.setAttribute("exam", exam);
        request.setAttribute("questions", questions);
        request.setAttribute("savedAnswers", savedAnswers);
        request.setAttribute("timeLeft", leftover / 1000); // seconds

        request.getRequestDispatcher("/WEB-INF/student/exam-take.jsp").forward(request, response);
    }

    private void saveAnswer(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        int resultId = Integer.parseInt(request.getParameter("resultId"));
        int questionId = Integer.parseInt(request.getParameter("questionId"));
        // Check owner
        Result r = resultDAO.getById(resultId);
        if (r == null || r.getUserId() != user.getUserId())
            return;

        // Clear old answer for this question
        studentAnswerDAO.deleteAnswers(resultId, questionId);

        String[] answerIds = request.getParameterValues("answerId");
        if (answerIds != null) {
            for (String aId : answerIds) {
                StudentAnswer sa = new StudentAnswer(resultId, questionId, Integer.parseInt(aId));
                studentAnswerDAO.addAnswer(sa);
            }
        }
        response.setStatus(200);
    }

    private void submitExam(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        int resultId = Integer.parseInt(request.getParameter("resultId"));
        Result result = resultDAO.getById(resultId);
        if (result == null || result.getUserId() != user.getUserId())
            return;

        if ("SUBMITTED".equals(result.getStatus())) {
            response.sendRedirect(request.getContextPath() + "/student/result?id=" + resultId);
            return;
        }

        Exam exam = examDAO.getById(result.getExamId());

        // Calculate Score
        List<Integer> qIds = studentAnswerDAO.getQuestionIdsForResult(resultId);
        List<Question> questions = questionDAO.getQuestionsByIds(qIds);
        Map<Integer, List<Integer>> studentChoiceMap = studentAnswerDAO.getStudentAnswers(resultId);

        double totalScore = 0;
        int correctCount = 0;

        for (Question q : questions) {
            List<Answer> correctAnswers = new ArrayList<>();
            for (Answer a : q.getAnswers()) {
                if (a.isCorrect())
                    correctAnswers.add(a);
            }

            List<Integer> selectedIds = studentChoiceMap.getOrDefault(q.getQuestionId(), new ArrayList<>());

            // Logic chấm điểm (Simplified: Đúng hết mới được điểm)
            // Hoặc từng câu đúng. Ở đây làm simple: Match exact set of correct answers
            boolean isCorrect = false;
            if (correctAnswers.size() == selectedIds.size()) {
                List<Integer> correctIds = new ArrayList<>();
                for (Answer a : correctAnswers)
                    correctIds.add(a.getAnswerId());

                if (correctIds.containsAll(selectedIds)) {
                    isCorrect = true;
                }
            }

            if (isCorrect) {
                totalScore += q.getPoints();
                correctCount++;
            }
        }

        // Finalize
        boolean isPassed = totalScore >= exam.getPassScore();
        Timestamp submitTime = new Timestamp(System.currentTimeMillis());
        int timeSpent = (int) ((submitTime.getTime() - result.getStartTime().getTime()) / 1000 / 60);

        resultDAO.updateSubmission(resultId, (float) totalScore, correctCount, isPassed, submitTime, timeSpent);

        response.sendRedirect(request.getContextPath() + "/student/result?id=" + resultId);
    }

    private void showResult(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        String resultIdStr = request.getParameter("id");
        if (resultIdStr == null || resultIdStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student/history");
            return;
        }
        int resultId = Integer.parseInt(resultIdStr);
        Result result = resultDAO.getById(resultId);
        if (result == null || result.getUserId() != user.getUserId()) {
            response.sendRedirect(request.getContextPath() + "/student/history");
            return;
        }
        request.setAttribute("result", result);
        request.getRequestDispatcher("/WEB-INF/student/result.jsp").forward(request, response);
    }

    private String getExamStatus(Exam exam, Timestamp now) {
        if (!"PUBLISHED".equals(exam.getStatus()))
            return "CLOSED";
        if (exam.getStartTime() != null && now.before(exam.getStartTime()))
            return "UPCOMING";
        if (exam.getEndTime() != null && now.after(exam.getEndTime()))
            return "CLOSED";
        return "OPEN";
    }
}
