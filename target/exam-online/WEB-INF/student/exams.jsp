<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <%@ page isELIgnored="false" %>
                <% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath()
                    + "/index.jsp" ); return; } %>
                    <!DOCTYPE html>
                    <html lang="vi">

                    <head>
                        <meta charset="UTF-8">
                        <meta name="viewport" content="width=device-width, initial-scale=1.0">
                        <title>Danh sách kỳ thi - Student Portal</title>
                        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                        <script src="https://unpkg.com/lucide@latest"></script>
                        <style>
                            .student-layout {
                                display: flex;
                                min-height: 100vh;
                            }

                            .student-sidebar {
                                width: 260px;
                                background: linear-gradient(135deg, #1e3a5f 0%, #2d5a87 100%);
                                color: white;
                                display: flex;
                                flex-direction: column;
                            }

                            .sidebar-brand {
                                padding: 20px;
                                border-bottom: 1px solid rgba(255, 255, 255, 0.1);
                            }

                            .sidebar-brand .brand-icon {
                                width: 40px;
                                height: 40px;
                                background: white;
                                border-radius: 10px;
                                display: flex;
                                align-items: center;
                                justify-content: center;
                                color: #1e3a5f;
                                font-weight: bold;
                                font-size: 18px;
                            }

                            .sidebar-brand h1 {
                                margin: 0;
                                font-size: 16px;
                                font-weight: 600;
                            }

                            .sidebar-brand span {
                                font-size: 12px;
                                opacity: 0.7;
                            }

                            .student-nav {
                                padding: 16px 0;
                                flex: 1;
                            }

                            .student-nav a {
                                display: flex;
                                align-items: center;
                                gap: 12px;
                                padding: 12px 20px;
                                color: rgba(255, 255, 255, 0.8);
                                transition: all 0.2s;
                                text-decoration: none;
                            }

                            .student-nav a:hover {
                                background: rgba(255, 255, 255, 0.1);
                                color: white;
                            }

                            .student-nav a.active {
                                background: rgba(255, 255, 255, 0.15);
                                color: white;
                                border-left: 3px solid white;
                            }

                            .student-nav a svg {
                                width: 20px;
                                height: 20px;
                            }

                            .student-main {
                                flex: 1;
                                background: #f5f7fa;
                            }

                            .student-header {
                                background: white;
                                padding: 16px 32px;
                                display: flex;
                                justify-content: space-between;
                                align-items: center;
                                border-bottom: 1px solid #e2e8f0;
                            }

                            .student-header h1 {
                                font-size: 20px;
                                font-weight: 600;
                                margin: 0;
                            }

                            .user-info {
                                display: flex;
                                align-items: center;
                                gap: 12px;
                            }

                            .user-info .avatar {
                                width: 36px;
                                height: 36px;
                                background: #e2e8f0;
                                border-radius: 50%;
                                display: flex;
                                align-items: center;
                                justify-content: center;
                            }

                            .student-content {
                                padding: 24px 32px;
                            }

                            .exam-grid {
                                display: grid;
                                grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
                                gap: 20px;
                            }

                            .exam-card {
                                background: white;
                                border-radius: 12px;
                                padding: 20px;
                                box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
                                display: flex;
                                flex-direction: column;
                                height: 100%;
                            }

                            .exam-header {
                                display: flex;
                                justify-content: space-between;
                                margin-bottom: 12px;
                            }

                            .badge {
                                padding: 4px 10px;
                                border-radius: 20px;
                                font-size: 12px;
                                font-weight: 500;
                            }

                            .badge-subject {
                                background: #e0f2fe;
                                color: #0369a1;
                            }

                            .badge-open {
                                background: #dcfce7;
                                color: #16a34a;
                            }

                            .badge-upcoming {
                                background: #fef3c7;
                                color: #d97706;
                            }

                            .badge-closed {
                                background: #fee2e2;
                                color: #dc2626;
                            }

                            .exam-title {
                                font-size: 18px;
                                font-weight: 600;
                                margin: 0 0 8px 0;
                                color: #1e293b;
                                line-height: 1.4;
                            }

                            .exam-info {
                                margin-bottom: 20px;
                                flex: 1;
                            }

                            .info-row {
                                display: flex;
                                align-items: center;
                                gap: 8px;
                                font-size: 14px;
                                color: #64748b;
                                margin-bottom: 6px;
                            }

                            .info-row svg {
                                width: 16px;
                                height: 16px;
                            }

                            .btn-exam {
                                padding: 10px 0;
                                border-radius: 8px;
                                font-weight: 500;
                                text-decoration: none;
                                text-align: center;
                                display: block;
                                margin-top: auto;
                            }

                            .btn-start {
                                background: #1e3a5f;
                                color: white;
                            }

                            .btn-start:hover {
                                background: #2d5a87;
                            }

                            .btn-disabled {
                                background: #94a3b8;
                                color: white;
                                cursor: not-allowed;
                            }
                        </style>
                    </head>

                    <body>
                        <div class="student-layout">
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
                                    <a href="${pageContext.request.contextPath}/student/dashboard">
                                        <i data-lucide="layout-grid"></i> Dashboard
                                    </a>
                                    <a href="${pageContext.request.contextPath}/student/exams" class="active">
                                        <i data-lucide="file-text"></i> Lịch thi
                                    </a>
                                    <a href="${pageContext.request.contextPath}/student/history">
                                        <i data-lucide="history"></i> Lịch sử thi
                                    </a>
                                </nav>
                                <div style="padding: 16px 20px; border-top: 1px solid rgba(255,255,255,0.1);">
                                    <a href="${pageContext.request.contextPath}/logout"
                                        style="display: flex; align-items: center; gap: 8px; color: rgba(255,255,255,0.8); text-decoration: none;">
                                        <i data-lucide="log-out"></i> Đăng xuất
                                    </a>
                                </div>
                            </aside>

                            <main class="student-main">
                                <header class="student-header">
                                    <h1>Tất cả kỳ thi</h1>
                                    <div class="user-info">
                                        <span>Xin chào, <strong>${sessionScope.currentUser.fullName}</strong></span>
                                        <div class="avatar"><i data-lucide="user"></i></div>
                                    </div>
                                </header>

                                <div class="student-content">
                                    <div class="exam-grid">
                                        <c:forEach var="exam" items="${exams}">
                                            <div class="exam-card">
                                                <div class="exam-header">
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

                                                <div class="exam-info">
                                                    <div class="info-row">
                                                        <i data-lucide="clock"></i> <span>Thời gian: ${exam.duration}
                                                            phút</span>
                                                    </div>
                                                    <div class="info-row">
                                                        <i data-lucide="help-circle"></i> <span>Số câu:
                                                            ${exam.totalQuestions} câu</span>
                                                    </div>
                                                    <div class="info-row">
                                                        <i data-lucide="calendar"></i> <span>
                                                            <fmt:formatDate value="${exam.startTime}"
                                                                pattern="dd/MM/yyyy HH:mm" />
                                                        </span>
                                                    </div>
                                                    <div class="info-row">
                                                        <i data-lucide="refresh-cw"></i> <span>Tối đa:
                                                            ${exam.maxAttempts} lần thi</span>
                                                    </div>
                                                </div>

                                                <c:set var="attempts" value="${examAttempts[exam.examId]}" />
                                                <c:choose>
                                                    <c:when test="${attempts >= exam.maxAttempts}">
                                                        <span class="btn-exam btn-disabled"
                                                            style="background: #22c55e;">Đã hoàn thành</span>
                                                    </c:when>
                                                    <c:when test="${exam.examStatus == 'OPEN'}">
                                                        <a href="${pageContext.request.contextPath}/student/exam/start?id=${exam.examId}"
                                                            class="btn-exam btn-start">
                                                            Vào thi ngay
                                                        </a>
                                                    </c:when>
                                                    <c:when test="${exam.examStatus == 'UPCOMING'}">
                                                        <span class="btn-exam btn-disabled">Chưa đến giờ</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="btn-exam btn-disabled">Đã đóng</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </c:forEach>
                                        <c:if test="${empty exams}">
                                            <div class="col-span-3 text-center py-8 text-muted">Không có kỳ thi nào.
                                            </div>
                                        </c:if>
                                    </div>
                                </div>
                            </main>
                        </div>
                        <script>lucide.createIcons();</script>
                    </body>

                    </html>