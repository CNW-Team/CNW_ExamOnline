<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page isELIgnored="false" %>
<%
    if (session.getAttribute("currentUser") == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bắt đầu thi - ${exam.title}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        body { background: linear-gradient(135deg, #1e3a5f 0%, #2d5a87 100%); min-height: 100vh; display: flex; align-items: center; justify-content: center; }
        .exam-start-card { background: white; border-radius: 16px; padding: 40px; max-width: 600px; width: 100%; box-shadow: 0 20px 60px rgba(0,0,0,0.3); }
        .exam-header { text-align: center; margin-bottom: 32px; }
        .exam-icon { width: 80px; height: 80px; background: linear-gradient(135deg, #1e3a5f 0%, #2d5a87 100%); border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 16px; }
        .exam-icon svg { width: 40px; height: 40px; color: white; }
        .exam-title { font-size: 24px; font-weight: 700; color: #1e293b; margin-bottom: 8px; }
        .exam-subject { color: #64748b; font-size: 14px; }
        .exam-details { background: #f8fafc; border-radius: 12px; padding: 20px; margin-bottom: 24px; }
        .detail-row { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px solid #e2e8f0; }
        .detail-row:last-child { border-bottom: none; }
        .detail-label { color: #64748b; display: flex; align-items: center; gap: 8px; }
        .detail-value { font-weight: 600; color: #1e293b; }
        .exam-rules { background: #fffbeb; border: 1px solid #fcd34d; border-radius: 12px; padding: 16px; margin-bottom: 24px; }
        .exam-rules h4 { color: #b45309; font-weight: 600; margin-bottom: 8px; display: flex; align-items: center; gap: 8px; }
        .exam-rules ul { margin: 0; padding-left: 20px; color: #92400e; font-size: 14px; }
        .exam-actions { display: flex; gap: 12px; }
        .btn { padding: 14px 28px; border-radius: 10px; font-weight: 600; text-decoration: none; display: flex; align-items: center; gap: 8px; justify-content: center; cursor: pointer; border: none; font-size: 16px; }
        .btn-primary { background: linear-gradient(135deg, #16a34a 0%, #22c55e 100%); color: white; flex: 1; }
        .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(22, 163, 74, 0.3); }
        .btn-secondary { background: #f1f5f9; color: #475569; }
        .btn-secondary:hover { background: #e2e8f0; }
    </style>
</head>
<body>
    <div class="exam-start-card">
        <div class="exam-header">
            <div class="exam-icon">
                <i data-lucide="file-text"></i>
            </div>
            <h1 class="exam-title">${exam.title}</h1>
            <p class="exam-subject">${exam.subjectName}</p>
        </div>

        <div class="exam-details">
            <div class="detail-row">
                <span class="detail-label"><i data-lucide="clock"></i> Thời gian làm bài</span>
                <span class="detail-value">${exam.duration} phút</span>
            </div>
            <div class="detail-row">
                <span class="detail-label"><i data-lucide="help-circle"></i> Số câu hỏi</span>
                <span class="detail-value">${exam.totalQuestions} câu</span>
            </div>
            <div class="detail-row">
                <span class="detail-label"><i data-lucide="target"></i> Điểm đạt</span>
                <span class="detail-value">${exam.passScore} điểm</span>
            </div>
            <div class="detail-row">
                <span class="detail-label"><i data-lucide="refresh-cw"></i> Số lần thi tối đa</span>
                <span class="detail-value">${exam.maxAttempts} lần</span>
            </div>
        </div>

        <div class="exam-rules">
            <h4><i data-lucide="alert-triangle"></i> Lưu ý quan trọng</h4>
            <ul>
                <li>Không được thoát khỏi trang thi khi đang làm bài</li>
                <li>Thời gian sẽ tự động đếm ngược từ khi bắt đầu</li>
                <li>Bài thi sẽ được tự động nộp khi hết thời gian</li>
                <li>Đảm bảo kết nối internet ổn định</li>
            </ul>
        </div>

        <div class="exam-actions">
            <a href="${pageContext.request.contextPath}/student/dashboard" class="btn btn-secondary">
                <i data-lucide="arrow-left"></i> Quay lại
            </a>
            <form action="${pageContext.request.contextPath}/student/exam/begin" method="post" style="flex: 1;">
                <input type="hidden" name="examId" value="${exam.examId}">
                <button type="submit" class="btn btn-primary" style="width: 100%;">
                    <i data-lucide="play"></i> Bắt đầu làm bài
                </button>
            </form>
        </div>
    </div>

    <script>lucide.createIcons();</script>
</body>
</html>
