<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
            <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
                <%@ page isELIgnored="false" %>
                    <% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath()
                        + "/index.jsp" ); return; } %>
                        <!DOCTYPE html>
                        <html lang="vi">

                        <head>
                            <meta charset="UTF-8">
                            <meta name="viewport" content="width=device-width, initial-scale=1.0">
                            <title>Lịch sử thi - Student Portal</title>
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

                                .result-card {
                                    background: white;
                                    border-radius: 12px;
                                    padding: 20px;
                                    margin-bottom: 16px;
                                    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
                                    display: flex;
                                    justify-content: space-between;
                                    align-items: center;
                                }

                                .result-info {
                                    flex: 1;
                                }

                                .result-badges {
                                    display: flex;
                                    gap: 8px;
                                    margin-bottom: 8px;
                                }

                                .result-badges .badge {
                                    padding: 4px 10px;
                                    border-radius: 20px;
                                    font-size: 12px;
                                    font-weight: 500;
                                }

                                .badge-passed {
                                    background: #dcfce7;
                                    color: #16a34a;
                                }

                                .badge-failed {
                                    background: #fee2e2;
                                    color: #dc2626;
                                }

                                .result-title {
                                    font-size: 16px;
                                    font-weight: 600;
                                    margin: 0 0 8px 0;
                                    color: #1e293b;
                                }

                                .result-meta {
                                    display: flex;
                                    gap: 16px;
                                    font-size: 13px;
                                    color: #64748b;
                                }

                                .result-meta span {
                                    display: flex;
                                    align-items: center;
                                    gap: 4px;
                                }

                                .result-score {
                                    text-align: center;
                                    padding: 16px 24px;
                                    background: #f8fafc;
                                    border-radius: 12px;
                                }

                                .score-value {
                                    font-size: 28px;
                                    font-weight: 700;
                                    color: #1e3a5f;
                                }

                                .score-label {
                                    font-size: 12px;
                                    color: #64748b;
                                }

                                .btn-review {
                                    padding: 10px 20px;
                                    border-radius: 8px;
                                    background: #e2e8f0;
                                    color: #475569;
                                    text-decoration: none;
                                    font-weight: 500;
                                }

                                .btn-review:hover {
                                    background: #cbd5e1;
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
                                        <a href="${pageContext.request.contextPath}/student/exams">
                                            <i data-lucide="file-text"></i> Lịch thi
                                        </a>
                                        <a href="${pageContext.request.contextPath}/student/history" class="active">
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
                                        <h1>Lịch sử thi</h1>
                                        <div class="user-info">
                                            <span>Xin chào, <strong>${sessionScope.currentUser.fullName}</strong></span>
                                            <div class="avatar"><i data-lucide="user"></i></div>
                                        </div>
                                    </header>

                                    <div class="student-content">
                                        <c:choose>
                                            <c:when test="${empty results}">
                                                <div class="text-center py-16">
                                                    <div
                                                        style="width: 80px; height: 80px; background: #f1f5f9; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 16px;">
                                                        <i data-lucide="inbox"
                                                            style="width: 40px; height: 40px; color: #94a3b8;"></i>
                                                    </div>
                                                    <h3 style="color: #64748b; font-weight: 500;">Bạn chưa tham gia kỳ
                                                        thi nào</h3>
                                                    <p style="color: #94a3b8; font-size: 14px;">Hãy tham gia các kỳ thi
                                                        đang mở để xem kết quả tại đây</p>
                                                    <a href="${pageContext.request.contextPath}/student/dashboard"
                                                        class="btn-review"
                                                        style="display: inline-block; margin-top: 16px;">
                                                        Xem danh sách kỳ thi
                                                    </a>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <c:forEach var="result" items="${results}">
                                                    <div class="result-card">
                                                        <div class="result-info">
                                                            <div class="result-badges">
                                                                <span
                                                                    class="badge ${result.passed ? 'badge-passed' : 'badge-failed'}">
                                                                    ${result.passed ? 'Đạt' : 'Không đạt'}
                                                                </span>
                                                            </div>
                                                            <h3 class="result-title">${result.examTitle}</h3>
                                                            <div class="result-meta">
                                                                <span><i data-lucide="check-circle"></i>
                                                                    ${result.correctAnswers}/${result.totalQuestions}
                                                                    câu đúng</span>
                                                                <span><i data-lucide="clock"></i> ${result.timeSpent}
                                                                    phút</span>
                                                                <span><i data-lucide="calendar"></i>
                                                                    <fmt:formatDate value="${result.submitTime}"
                                                                        pattern="dd/MM/yyyy HH:mm" />
                                                                </span>
                                                            </div>
                                                        </div>
                                                        <div style="display: flex; align-items: center; gap: 16px;">
                                                            <div class="result-score">
                                                                <div class="score-value">${result.score}</div>
                                                                <div class="score-label">điểm</div>
                                                            </div>
                                                            <a href="${pageContext.request.contextPath}/student/result?id=${result.resultId}"
                                                                class="btn-review">
                                                                Xem chi tiết
                                                            </a>
                                                        </div>
                                                    </div>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </main>
                            </div>

                            <script>lucide.createIcons();</script>
                        </body>

                        </html>