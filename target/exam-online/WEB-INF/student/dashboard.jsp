<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page isELIgnored="false" %>
<%
    if (session.getAttribute("currentUser") == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    com.exam.model.User currentUser = (com.exam.model.User) session.getAttribute("currentUser");
    if ("ADMIN".equals(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Student Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        .student-layout { display: flex; min-height: 100vh; }
        .student-sidebar { width: 260px; background: linear-gradient(135deg, #1e3a5f 0%, #2d5a87 100%); color: white; display: flex; flex-direction: column; }
        .sidebar-brand { padding: 20px; border-bottom: 1px solid rgba(255,255,255,0.1); }
        .sidebar-brand .brand-icon { width: 40px; height: 40px; background: white; border-radius: 10px; display: flex; align-items: center; justify-content: center; color: #1e3a5f; font-weight: bold; font-size: 18px; }
        .sidebar-brand h1 { margin: 0; font-size: 16px; font-weight: 600; }
        .sidebar-brand span { font-size: 12px; opacity: 0.7; }
        .student-nav { padding: 16px 0; flex: 1; }
        .student-nav a { display: flex; align-items: center; gap: 12px; padding: 12px 20px; color: rgba(255,255,255,0.8); transition: all 0.2s; text-decoration: none; }
        .student-nav a:hover { background: rgba(255,255,255,0.1); color: white; }
        .student-nav a.active { background: rgba(255,255,255,0.15); color: white; border-left: 3px solid white; }
        .student-nav a svg { width: 20px; height: 20px; }
        .student-main { flex: 1; background: #f5f7fa; }
        .student-header { background: white; padding: 16px 32px; display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #e2e8f0; }
        .student-header h1 { font-size: 20px; font-weight: 600; margin: 0; }
        .user-info { display: flex; align-items: center; gap: 12px; }
        .user-info .avatar { width: 36px; height: 36px; background: #e2e8f0; border-radius: 50%; display: flex; align-items: center; justify-content: center; }
        .student-content { padding: 24px 32px; }
        
        .stat-cards { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin-bottom: 24px; }
        .stat-card { background: white; border-radius: 12px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
        .stat-card.primary { background: linear-gradient(135deg, #1e3a5f 0%, #2d5a87 100%); color: white; }
        .stat-card h3 { font-size: 14px; font-weight: 500; margin: 0 0 8px 0; opacity: 0.9; }
        .stat-card .value { font-size: 32px; font-weight: 700; }
        
        .tab-nav { display: flex; gap: 24px; border-bottom: 2px solid #e2e8f0; margin-bottom: 20px; }
        .tab-nav a { padding: 12px 0; color: #64748b; text-decoration: none; border-bottom: 2px solid transparent; margin-bottom: -2px; }
        .tab-nav a.active { color: #1e3a5f; border-bottom-color: #1e3a5f; font-weight: 500; }
        
        .exam-card { background: white; border-radius: 12px; padding: 20px; margin-bottom: 16px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); display: flex; justify-content: space-between; align-items: center; }
        .exam-info { flex: 1; }
        .exam-badges { display: flex; gap: 8px; margin-bottom: 8px; }
        .exam-badges .badge { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 500; }
        .badge-subject { background: #e0f2fe; color: #0369a1; }
        .badge-open { background: #dcfce7; color: #16a34a; }
        .badge-upcoming { background: #fef3c7; color: #d97706; }
        .badge-closed { background: #fee2e2; color: #dc2626; }
        .exam-title { font-size: 16px; font-weight: 600; margin: 0 0 8px 0; color: #1e293b; }
        .exam-meta { display: flex; gap: 16px; font-size: 13px; color: #64748b; }
        .exam-meta span { display: flex; align-items: center; gap: 4px; }
        
        .btn-exam { padding: 10px 20px; border-radius: 8px; font-weight: 500; text-decoration: none; display: inline-block; }
        .btn-start { background: #1e3a5f; color: white; }
        .btn-start:hover { background: #2d5a87; }
        .btn-disabled { background: #94a3b8; color: white; cursor: not-allowed; }
        .btn-review { background: #e2e8f0; color: #475569; }
        .btn-review:hover { background: #cbd5e1; }
    </style>
</head>
<body>
    <div class="student-layout">
        <!-- Sidebar -->
        <aside class="student-sidebar">
            <div class="sidebar-brand">
                <div class="flex items-center gap-3">
                    <div class="brand-icon">E</div>
                    <div>
                        <h1>Exam System</h1>
                        <span>Student Portal</span>
                    </div>
                </div>
            </div>
            <nav class="student-nav">
                <a href="${pageContext.request.contextPath}/student/dashboard" class="active">
                    <i data-lucide="layout-grid"></i> Dashboard
                </a>
                <a href="${pageContext.request.contextPath}/student/exams">
                    <i data-lucide="file-text"></i> Lịch thi
                </a>
                <a href="${pageContext.request.contextPath}/student/history">
                    <i data-lucide="history"></i> Lịch sử thi
                </a>
            </nav>
            <div style="padding: 16px 20px; border-top: 1px solid rgba(255,255,255,0.1);">
                <a href="${pageContext.request.contextPath}/logout" style="display: flex; align-items: center; gap: 8px; color: rgba(255,255,255,0.8); text-decoration: none;">
                    <i data-lucide="log-out"></i> Đăng xuất
                </a>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="student-main">
            <header class="student-header">
                <h1>Dashboard</h1>
                <div class="user-info">
                    <span>Xin chào, <strong>${sessionScope.currentUser.fullName}</strong></span>
                    <div class="avatar">
                        <i data-lucide="user"></i>
                    </div>
                </div>
            </header>

            <div class="student-content">
                <!-- Stats -->
                <div class="stat-cards">
                    <div class="stat-card primary">
                        <h3>Kỳ thi đang mở</h3>
                        <div class="value">${openExams}</div>
                    </div>
                    <div class="stat-card">
                        <h3>Sắp diễn ra</h3>
                        <div class="value">${upcomingExams}</div>
                    </div>
                    <div class="stat-card">
                        <h3>Đã hoàn thành</h3>
                        <div class="value">${completedExams}</div>
                    </div>
                </div>

                <!-- Tabs -->
                <div class="tab-nav">
                    <a href="?tab=available" class="${param.tab != 'history' ? 'active' : ''}">Sắp diễn ra / Đang mở</a>
                    <a href="?tab=history" class="${param.tab == 'history' ? 'active' : ''}">Lịch sử thi</a>
                </div>

                <!-- Exam List -->
                <c:choose>
                    <c:when test="${param.tab == 'history'}">
                        <!-- History -->
                        <c:forEach var="result" items="${examHistory}">
                            <div class="exam-card">
                                <div class="exam-info">
                                    <div class="exam-badges">
                                        <span class="badge badge-subject">${result.subjectName}</span>
                                        <span class="badge ${result.score >= result.passScore ? 'badge-open' : 'badge-closed'}">
                                            ${result.score >= result.passScore ? 'Đạt' : 'Không đạt'}
                                        </span>
                                    </div>
                                    <h3 class="exam-title">${result.examTitle}</h3>
                                    <div class="exam-meta">
                                        <span><i data-lucide="star"></i> ${result.score}/${result.totalScore} điểm</span>
                                        <span><i data-lucide="check-circle"></i> ${result.correctAnswers}/${result.totalQuestions} câu đúng</span>
                                        <span><i data-lucide="calendar"></i> <fmt:formatDate value="${result.submittedAt}" pattern="dd/MM/yyyy HH:mm"/></span>
                                    </div>
                                </div>
                                <a href="${pageContext.request.contextPath}/student/result?id=${result.resultId}" class="btn-exam btn-review">
                                    Xem chi tiết
                                </a>
                            </div>
                        </c:forEach>
                        <c:if test="${empty examHistory}">
                            <div class="text-center py-8 text-muted">Bạn chưa tham gia kỳ thi nào.</div>
                        </c:if>
                    </c:when>
                    <c:otherwise>
                        <!-- Available Exams -->
                        <c:forEach var="exam" items="${availableExams}">
                            <div class="exam-card">
                                <div class="exam-info">
                                    <div class="exam-badges">
                                        <span class="badge badge-subject">${exam.subjectName}</span>
                                        <c:choose>
                                            <c:when test="${exam.examStatus == 'OPEN'}">
                                                <span class="badge badge-open">Đang mở</span>
                                            </c:when>
                                            <c:when test="${exam.examStatus == 'UPCOMING'}">
                                                <span class="badge badge-upcoming">Sắp tới</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-closed">Đã đóng</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <h3 class="exam-title">${exam.title}</h3>
                                    <div class="exam-meta">
                                        <span><i data-lucide="clock"></i> ${exam.duration} phút</span>
                                        <span><i data-lucide="calendar"></i> <fmt:formatDate value="${exam.startTime}" pattern="yyyy-MM-dd HH:mm"/></span>
                                        <span><i data-lucide="help-circle"></i> ${exam.totalQuestions} câu</span>
                                    </div>
                                </div>
                                <c:choose>
                                    <c:when test="${exam.examStatus == 'OPEN'}">
                                        <a href="${pageContext.request.contextPath}/student/exam/start?id=${exam.examId}" class="btn-exam btn-start">
                                            Vào thi ngay
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="btn-exam btn-disabled">Chưa đến giờ</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </c:forEach>
                        <c:if test="${empty availableExams}">
                            <div class="text-center py-8 text-muted">Không có kỳ thi nào hiện tại.</div>
                        </c:if>
                    </c:otherwise>
                </c:choose>
            </div>
        </main>
    </div>

    <script>lucide.createIcons();</script>
</body>
</html>
