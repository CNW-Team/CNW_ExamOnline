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
                            <title>Lịch sử thi - ${student.fullName}</title>
                            <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                            <script src="https://unpkg.com/lucide@latest"></script>
                        </head>

                        <body class="bg-neutral-light">
                            <div class="admin-layout">
                                <jsp:include page="/admin/includes/sidebar.jsp" />

                                <main class="main-content">
                                    <header class="top-header">
                                        <h1 class="page-title">Lịch sử thi</h1>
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
                                        <div class="mb-4">
                                            <a href="${not empty redirectClassId ? pageContext.request.contextPath.concat('/admin/classes?action=view&id=').concat(redirectClassId) : pageContext.request.contextPath.concat('/admin/students')}"
                                                class="btn btn-ghost">
                                                <i data-lucide="arrow-left"></i> Quay lại
                                            </a>
                                        </div>

                                        <!-- Student Info Card -->
                                        <div class="card mb-4">
                                            <div class="card-body">
                                                <div class="flex items-center gap-4">
                                                    <div class="w-16 h-16 rounded-full flex items-center justify-center text-white font-bold text-xl"
                                                        style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
                                                        ${fn:substring(student.fullName, 0, 1)}
                                                    </div>
                                                    <div>
                                                        <h2 class="text-lg font-bold">${student.fullName}</h2>
                                                        <div class="text-sm text-muted">
                                                            <span class="font-mono">${student.studentCode}</span>
                                                            <c:if test="${not empty student.className}">
                                                                • <span
                                                                    class="badge badge-primary">${student.className}</span>
                                                            </c:if>
                                                        </div>
                                                        <div class="text-sm text-muted mt-1">
                                                            <i data-lucide="mail" class="w-4 h-4 inline"></i>
                                                            ${student.email}
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Exam History -->
                                        <div class="card">
                                            <div class="card-header">
                                                <h3 class="card-title flex items-center gap-2">
                                                    <i data-lucide="history"></i> Lịch sử các bài thi
                                                </h3>
                                            </div>
                                            <div class="card-body p-0">
                                                <div class="table-responsive">
                                                    <table class="table">
                                                        <thead>
                                                            <tr>
                                                                <th>STT</th>
                                                                <th>Đề thi</th>
                                                                <th class="text-center">Đúng/Tổng</th>
                                                                <th class="text-center">Điểm</th>
                                                                <th class="text-center">Kết quả</th>
                                                                <th>Thời gian làm</th>
                                                                <th>Nộp lúc</th>
                                                                <th>Thao tác</th>
                                                            </tr>
                                                        </thead>
                                                        <tbody>
                                                            <c:choose>
                                                                <c:when test="${empty results}">
                                                                    <tr>
                                                                        <td colspan="8"
                                                                            class="text-center text-muted py-8">
                                                                            <i data-lucide="inbox"
                                                                                class="w-12 h-12 mx-auto mb-2 opacity-50"></i>
                                                                            <p>Sinh viên chưa thi bài nào</p>
                                                                        </td>
                                                                    </tr>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <c:forEach var="r" items="${results}"
                                                                        varStatus="idx">
                                                                        <tr>
                                                                            <td>${idx.count}</td>
                                                                            <td>
                                                                                <div class="font-medium">${r.examTitle}
                                                                                </div>
                                                                            </td>
                                                                            <td class="text-center">
                                                                                <span
                                                                                    class="text-success font-medium">${r.correctAnswers}</span>
                                                                                <span class="text-muted">/
                                                                                    ${r.totalQuestions}</span>
                                                                            </td>
                                                                            <td class="text-center">
                                                                                <span
                                                                                    class="font-bold text-lg ${r.passed ? 'text-success' : 'text-danger'}">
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
                                                                            <td>
                                                                                <c:set var="mins"
                                                                                    value="${r.timeSpent / 60}" />
                                                                                <c:set var="secs"
                                                                                    value="${r.timeSpent % 60}" />
                                                                                <fmt:formatNumber value="${mins}"
                                                                                    maxFractionDigits="0" /> phút
                                                                                <fmt:formatNumber value="${secs}"
                                                                                    maxFractionDigits="0" /> giây
                                                                            </td>
                                                                            <td class="text-sm">
                                                                                <fmt:formatDate value="${r.submitTime}"
                                                                                    pattern="dd/MM/yyyy HH:mm" />
                                                                            </td>
                                                                            <td>
                                                                                <div class="flex items-center gap-1">
                                                                                    <a href="${pageContext.request.contextPath}/admin/results?action=detail&id=${r.resultId}"
                                                                                        class="btn btn-sm btn-ghost text-primary"
                                                                                        title="Xem chi tiết bài làm">
                                                                                        <i
                                                                                            data-lucide="file-search"></i>
                                                                                    </a>
                                                                                    <a href="${pageContext.request.contextPath}/admin/exams?action=view&id=${r.examId}"
                                                                                        class="btn btn-sm btn-ghost"
                                                                                        title="Xem đề thi">
                                                                                        <i data-lucide="file-text"></i>
                                                                                    </a>
                                                                                </div>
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