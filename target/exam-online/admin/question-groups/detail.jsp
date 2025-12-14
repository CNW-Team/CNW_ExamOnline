<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
            <%@ page isELIgnored="false" %>
                <% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath()
                    + "/index.jsp" ); return; } %>
                    <!DOCTYPE html>
                    <html lang="vi">

                    <head>
                        <meta charset="UTF-8">
                        <meta name="viewport" content="width=device-width, initial-scale=1.0">
                        <title>Chi tiết Bộ Câu Hỏi - Admin</title>
                        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                        <script src="https://unpkg.com/lucide@latest"></script>
                    </head>

                    <body class="bg-neutral-light">
                        <div class="admin-layout">
                            <jsp:include page="/admin/includes/sidebar.jsp" />

                            <main class="main-content">
                                <header class="top-header">
                                    <h1 class="page-title">Chi Tiết Bộ Câu Hỏi</h1>
                                </header>

                                <div class="content-area">
                                    <c:if test="${not empty sessionScope.successMessage}">
                                        <div class="alert alert-success flex items-center gap-2 mb-4">
                                            <i data-lucide="check-circle"></i> ${sessionScope.successMessage}
                                        </div>
                                        <c:remove var="successMessage" scope="session" />
                                    </c:if>

                                    <!-- Header Info -->
                                    <div class="flex justify-between items-start mb-6">
                                        <div>
                                            <a href="${pageContext.request.contextPath}/admin/question-groups?subjectId=${group.subjectId}"
                                                class="flex items-center text-sm text-muted hover:text-primary mb-2">
                                                <i data-lucide="arrow-left" class="w-4 h-4 mr-1"></i> Quay lại danh sách
                                            </a>
                                            <h2 class="text-2xl font-bold mb-1">${group.title}</h2>
                                            <p class="text-neutral-600 max-w-2xl">${group.contentText}</p>
                                        </div>
                                        <div class="flex gap-2">
                                            <a href="${pageContext.request.contextPath}/admin/question-groups?action=edit&id=${group.groupId}"
                                                class="btn btn-ghost">
                                                <i data-lucide="edit-2"></i> Chỉnh sửa
                                            </a>
                                            <a href="${pageContext.request.contextPath}/admin/questions?action=new&subjectId=${group.subjectId}&groupId=${group.groupId}&redirect=group"
                                                class="btn btn-primary">
                                                <i data-lucide="plus-circle"></i> Thêm câu hỏi vào bộ này
                                            </a>
                                        </div>
                                    </div>

                                    <!-- Questions List -->
                                    <div class="card">
                                        <div class="card-header border-b p-4 flex justify-between items-center">
                                            <h3 class="font-semibold text-lg">Danh sách câu hỏi
                                                (${fn:length(questions)})</h3>
                                            <span class="text-xs text-muted">Sắp xếp theo thời gian tạo</span>
                                        </div>
                                        <div class="divide-y">
                                            <c:choose>
                                                <c:when test="${empty questions}">
                                                    <div class="p-8 text-center text-muted">
                                                        <div class="flex justify-center mb-2"><i
                                                                data-lucide="help-circle"
                                                                class="w-8 h-8 opacity-20"></i></div>
                                                        <p>Chưa có câu hỏi nào trong bộ này.</p>
                                                        <a href="${pageContext.request.contextPath}/admin/questions?action=new&subjectId=${group.subjectId}&groupId=${group.groupId}&redirect=group"
                                                            class="text-primary hover:underline mt-2 inline-block">Thêm
                                                            câu hỏi ngay</a>
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:forEach var="q" items="${questions}" varStatus="status">
                                                        <div
                                                            class="p-4 hover:bg-neutral-50 flex gap-4 transition-colors group">
                                                            <div
                                                                class="w-8 flex-shrink-0 flex items-center justify-center font-bold text-neutral-300">
                                                                ${status.count}
                                                            </div>
                                                            <div class="flex-1">
                                                                <div class="flex items-center gap-2 mb-1">
                                                                    <span
                                                                        class="badge ${q.level == 'EASY' ? 'badge-success' : q.level == 'HARD' ? 'badge-danger' : 'badge-warning'} text-xs">
                                                                        ${q.level}
                                                                    </span>
                                                                    <span class="text-xs text-muted">ID:
                                                                        ${q.questionId}</span>
                                                                </div>
                                                                <div class="font-medium mb-1 line-clamp-2">${q.content}
                                                                </div>
                                                                <div class="text-xs text-muted">
                                                                    ${q.points} điểm • ${q.questionType}
                                                                </div>
                                                            </div>
                                                            <div
                                                                class="flex items-center gap-2 opacity-0 group-hover:opacity-100 transition-opacity">
                                                                <a href="${pageContext.request.contextPath}/admin/questions?action=edit&id=${q.questionId}&redirect=group&groupId=${group.groupId}"
                                                                    class="btn btn-sm btn-ghost text-primary"
                                                                    title="Sửa câu hỏi">
                                                                    <i data-lucide="edit"></i>
                                                                </a>
                                                                <!-- Remove from group button (optional - assumes update question to null group) -->
                                                            </div>
                                                        </div>
                                                    </c:forEach>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </div>
                            </main>
                        </div>
                        <script>
                            lucide.createIcons();
                        </script>
                    </body>

                    </html>