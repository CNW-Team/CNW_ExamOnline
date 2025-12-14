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
                            <title>Kết quả thi - ${exam.title}</title>
                            <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                            <script src="https://unpkg.com/lucide@latest"></script>
                            <style>
                                .stats-grid {
                                    display: grid;
                                    grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
                                    gap: 16px;
                                    margin-bottom: 24px;
                                }

                                .stat-card {
                                    background: white;
                                    padding: 20px;
                                    border-radius: 12px;
                                    text-align: center;
                                    border: 1px solid #e2e8f0;
                                }

                                .stat-card .value {
                                    font-size: 28px;
                                    font-weight: bold;
                                    color: #1e293b;
                                }

                                .stat-card .label {
                                    font-size: 13px;
                                    color: #64748b;
                                    margin-top: 4px;
                                }

                                .stat-card.primary {
                                    border-left: 4px solid #667eea;
                                }

                                .stat-card.success {
                                    border-left: 4px solid #22c55e;
                                }

                                .stat-card.warning {
                                    border-left: 4px solid #eab308;
                                }

                                .stat-card.danger {
                                    border-left: 4px solid #ef4444;
                                }
                            </style>
                        </head>

                        <body class="bg-neutral-light">
                            <div class="admin-layout">
                                <jsp:include page="/admin/includes/sidebar.jsp" />

                                <main class="main-content">
                                    <header class="top-header">
                                        <h1 class="page-title">Kết quả thi</h1>
                                        <div class="user-menu">
                                            <div class="flex items-center gap-2">
                                                <div class="user-avatar">
                                                    ${fn:substring(sessionScope.currentUser.fullName, 0, 1)}</div>
                                                <span
                                                    class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
                                            </div>
                                        </div>
                                    </header>

                                    <div class="content-area">
                                        <!-- Back button -->
                                        <div class="mb-4 flex items-center gap-2">
                                            <a href="${pageContext.request.contextPath}/admin/exams"
                                                class="btn btn-ghost">
                                                <i data-lucide="arrow-left"></i> Quay lại
                                            </a>
                                            <a href="${pageContext.request.contextPath}/admin/exams?action=view&id=${exam.examId}"
                                                class="btn btn-outline-primary">
                                                <i data-lucide="file-text"></i> Xem đề thi
                                            </a>
                                        </div>

                                        <!-- Exam Info -->
                                        <div class="card mb-4">
                                            <div class="card-body">
                                                <div class="flex items-center gap-4">
                                                    <div class="w-12 h-12 rounded-lg flex items-center justify-center text-white font-bold text-lg"
                                                        style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
                                                        ${fn:substring(exam.examCode, 0, 2)}
                                                    </div>
                                                    <div>
                                                        <h2 class="text-lg font-bold">${exam.title}</h2>
                                                        <div class="text-sm text-muted">
                                                            <span class="badge badge-primary">${exam.subjectName}</span>
                                                            <span class="ml-2">Mã đề: ${exam.examCode}</span>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Statistics -->
                                        <div class="stats-grid">
                                            <div class="stat-card primary">
                                                <div class="value">${totalAttempts}</div>
                                                <div class="label">Lượt thi</div>
                                            </div>
                                            <div class="stat-card success">
                                                <div class="value">${passedCount}</div>
                                                <div class="label">Đạt</div>
                                            </div>
                                            <div class="stat-card danger">
                                                <div class="value">${totalAttempts - passedCount}</div>
                                                <div class="label">Không đạt</div>
                                            </div>
                                            <div class="stat-card warning">
                                                <div class="value">
                                                    <fmt:formatNumber value="${avgScore}" maxFractionDigits="1" />
                                                </div>
                                                <div class="label">Điểm TB</div>
                                            </div>
                                        </div>

                                        <!-- Results Table -->
                                        <div class="card">
                                            <div class="card-header">
                                                <h3 class="card-title flex items-center gap-2">
                                                    <i data-lucide="users"></i> Danh sách kết quả
                                                </h3>
                                            </div>
                                            <div class="card-body p-0">
                                                <div class="table-responsive">
                                                    <table class="table">
                                                        <thead>
                                                            <tr>
                                                                <th>STT</th>
                                                                <th>MSSV</th>
                                                                <th>Họ tên</th>
                                                                <th>Lớp</th>
                                                                <th class="text-center">Đúng/Tổng</th>
                                                                <th class="text-center">Điểm</th>
                                                                <th class="text-center">Trạng thái</th>
                                                                <th>Thời gian nộp</th>
                                                                <th>Thao tác</th>
                                                            </tr>
                                                        </thead>
                                                        <tbody>
                                                            <c:choose>
                                                                <c:when test="${empty results}">
                                                                    <tr>
                                                                        <td colspan="9"
                                                                            class="text-center text-muted py-8">
                                                                            <i data-lucide="inbox"
                                                                                class="w-12 h-12 mx-auto mb-2 opacity-50"></i>
                                                                            <p>Chưa có sinh viên nào thi đề này</p>
                                                                        </td>
                                                                    </tr>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <c:forEach var="r" items="${results}"
                                                                        varStatus="idx">
                                                                        <tr>
                                                                            <td>${idx.count}</td>
                                                                            <td><span
                                                                                    class="font-mono text-sm">${r.studentCode}</span>
                                                                            </td>
                                                                            <td><span
                                                                                    class="font-medium">${r.studentName}</span>
                                                                            </td>
                                                                            <td><span
                                                                                    class="badge badge-neutral">${r.className}</span>
                                                                            </td>
                                                                            <td class="text-center">
                                                                                <span
                                                                                    class="text-success font-medium">${r.correctAnswers}</span>
                                                                                <span class="text-muted">/
                                                                                    ${r.totalQuestions}</span>
                                                                            </td>
                                                                            <td class="text-center">
                                                                                <span
                                                                                    class="font-bold ${r.passed ? 'text-success' : 'text-danger'}">
                                                                                    <fmt:formatNumber value="${r.score}"
                                                                                        maxFractionDigits="1" />
                                                                                </span>
                                                                            </td>
                                                                            <td class="text-center">
                                                                                <c:choose>
                                                                                    <c:when test="${r.passed}">
                                                                                        <span
                                                                                            class="badge badge-success">Đạt</span>
                                                                                    </c:when>
                                                                                    <c:otherwise>
                                                                                        <span
                                                                                            class="badge badge-danger">Không
                                                                                            đạt</span>
                                                                                    </c:otherwise>
                                                                                </c:choose>
                                                                            </td>
                                                                            <td class="text-sm">
                                                                                <fmt:formatDate value="${r.submitTime}"
                                                                                    pattern="dd/MM/yyyy HH:mm" />
                                                                            </td>
                                                                             <td class="text-center">
                                                                                <a href="${pageContext.request.contextPath}/admin/exams?action=result-detail&resultId=${r.resultId}" 
                                                                                   class="inline-flex items-center justify-center w-8 h-8 text-blue-600 bg-blue-50 rounded-lg hover:bg-blue-100 transition-colors"
                                                                                   title="Xem chi tiết">
                                                                                    <i data-lucide="eye" class="w-4 h-4"></i>
                                                                                </a>
                                                                            </td>
                                                                        </tr>
                                                                    </c:forEach>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </tbody>
                                                    </table>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </main>
                            </div>

                            <script>lucide.createIcons();</script>
                        </body>

                        </html>