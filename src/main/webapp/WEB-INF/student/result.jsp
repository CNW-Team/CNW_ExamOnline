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
    <title>Kết quả thi - ${result.examTitle}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        body { background: #f5f7fa; min-height: 100vh; padding: 40px; }
        .result-container { max-width: 800px; margin: 0 auto; }
        .result-header { background: white; border-radius: 16px; padding: 32px; text-align: center; margin-bottom: 24px; box-shadow: 0 4px 12px rgba(0,0,0,0.05); }
        .score-circle { width: 120px; height: 120px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 20px; border: 8px solid; position: relative; }
        .score-circle.passed { border-color: #dcfce7; color: #16a34a; }
        .score-circle.failed { border-color: #fee2e2; color: #dc2626; }
        .score-number { font-size: 36px; font-weight: 700; }
        .result-status { font-size: 24px; font-weight: 600; margin-bottom: 8px; }
        .passed .result-status { color: #16a34a; }
        .failed .result-status { color: #dc2626; }
        
        .result-stats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-top: 32px; border-top: 1px solid #e2e8f0; paddingTop: 32px; }
        .stat-item { text-align: center; }
        .stat-value { font-size: 24px; font-weight: 600; color: #1e293b; color: #1e3a5f; }
        .stat-label { color: #64748b; font-size: 14px; margin-top: 4px; }
        
        .action-buttons { display: flex; justify-content: center; gap: 16px; margin-top: 24px; }
        .btn { padding: 12px 24px; border-radius: 8px; font-weight: 500; text-decoration: none; display: flex; align-items: center; gap: 8px; }
        .btn-home { background: #1e3a5f; color: white; }
        .btn-history { background: white; color: #1e3a5f; border: 1px solid #e2e8f0; }
    </style>
</head>
<body>
    <div class="result-container">
        <div class="result-header">
            <h1 class="text-2xl font-bold text-gray-800 mb-2">${result.examTitle}</h1>
            <p class="text-gray-500 mb-8">Môn thi: ${result.subjectName}</p>
            
            <div class="score-circle ${result.passed ? 'passed' : 'failed'}">
                <span class="score-number">${result.score}</span>
            </div>
            
            <div class="${result.passed ? 'passed' : 'failed'}">
                <div class="result-status">${result.passed ? 'ĐẠT' : 'KHÔNG ĐẠT'}</div>
                <p class="text-gray-500">Hoàn thành lúc <fmt:formatDate value="${result.submitTime}" pattern="HH:mm dd/MM/yyyy"/></p>
            </div>
            
            <div class="result-stats">
                <div class="stat-item">
                    <div class="stat-value">${result.correctAnswers}/${result.totalQuestions}</div>
                    <div class="stat-label">Câu trả lời đúng</div>
                </div>
                <div class="stat-item">
                    <div class="stat-value">${result.timeSpent} phút</div>
                    <div class="stat-label">Thời gian làm bài</div>
                </div>
                <div class="stat-item">
                    <div class="stat-value">#${result.attemptNumber}</div>
                    <div class="stat-label">Lần thi</div>
                </div>
            </div>
        </div>
        
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/student/dashboard" class="btn btn-home">
                <i data-lucide="layout-grid"></i> Về Dashboard
            </a>
            <a href="${pageContext.request.contextPath}/student/history" class="btn btn-history">
                <i data-lucide="history"></i> Xem lịch sử lỗi
            </a>
        </div>
    </div>
    <script>lucide.createIcons();</script>
</body>
</html>
