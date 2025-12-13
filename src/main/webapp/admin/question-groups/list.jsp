<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ page isELIgnored="false" %>
<% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath() + "/index.jsp" ); return; } %>
<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Bộ Câu Hỏi - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>

<body class="bg-neutral-light">
    <div class="admin-layout">
        <jsp:include page="/admin/includes/sidebar.jsp" />

        <main class="main-content">
            <header class="top-header">
                <h1 class="page-title">Bộ Câu Hỏi (Question Sets)</h1>
                <div class="user-menu">
                    <span class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
                </div>
            </header>

            <div class="content-area">
                <!-- Alert Messages -->
                <c:if test="${not empty sessionScope.successMessage}">
                    <div class="alert alert-success flex items-center gap-2 mb-4">
                        <i data-lucide="check-circle"></i>
                        ${sessionScope.successMessage}
                    </div>
                    <c:remove var="successMessage" scope="session" />
                </c:if>
                <c:if test="${not empty sessionScope.errorMessage}">
                    <div class="alert alert-danger flex items-center gap-2 mb-4">
                        <i data-lucide="alert-circle"></i>
                        ${sessionScope.errorMessage}
                    </div>
                    <c:remove var="errorMessage" scope="session" />
                </c:if>

                <div class="page-header">
                    <div>
                        <h2 class="text-xl font-semibold">Danh sách Bộ câu hỏi</h2>
                        <p class="text-sm text-muted">Quản lý đóng gói câu hỏi theo từng bộ đề/chương</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/question-groups?action=new"
                        class="btn btn-primary">
                        <i data-lucide="plus"></i> Tạo bộ mới
                    </a>
                </div>

                <!-- Filter -->
                <div class="filter-bar mb-6">
                    <form action="${pageContext.request.contextPath}/admin/question-groups" method="get"
                        class="flex items-end gap-4 w-full">
                        <input type="hidden" name="action" value="list">
                        <div class="form-group flex-1 max-w-xs">
                            <label class="form-label">Lọc theo môn học</label>
                            <select name="subjectId" class="form-select" onchange="this.form.submit()">
                                <option value="0">-- Tất cả môn học --</option>
                                <c:forEach var="s" items="${subjects}">
                                    <option value="${s.subjectId}" ${selectedSubjectId==s.subjectId ? 'selected' : '' }>
                                        ${s.subjectCode} - ${s.subjectName}
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                    </form>
                </div>

                <!-- Table List -->
                <div class="table-container">
                    <table class="table">
                        <thead>
                            <tr>
                                <th style="width: 60px;">#</th>
                                <th style="width: 200px;">Môn học</th>
                                <th>Tên bộ câu hỏi</th>
                                <th>Mô tả</th>
                                <th style="width: 120px;">Số câu hỏi</th>
                                <th style="width: 150px;">Ngày tạo</th>
                                <th style="width: 120px;">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty groups}">
                                    <tr>
                                        <td colspan="7">
                                            <div class="empty-state">
                                                <div class="empty-icon"><i data-lucide="inbox"></i></div>
                                                <h3>Chưa có bộ câu hỏi nào</h3>
                                                <p>Hãy tạo bộ câu hỏi đầu tiên</p>
                                            </div>
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="g" items="${groups}" varStatus="loop">
                                        <tr class="hover:bg-neutral-50 transition-colors">
                                            <td class="text-muted text-center">${loop.index + 1}</td>
                                            <td>
                                                <span class="badge badge-neutral font-mono">${g.subjectName}</span>
                                            </td>
                                            <td>
                                                <a href="${pageContext.request.contextPath}/admin/question-groups?action=detail&id=${g.groupId}"
                                                    class="font-medium text-neutral-800 hover:text-primary">
                                                    ${g.title}
                                                </a>
                                            </td>
                                            <td class="text-muted text-sm">
                                                ${fn:substring(g.contentText, 0, 50)}${fn:length(g.contentText) > 50 ? '...' : ''}
                                            </td>
                                            <td class="text-center font-medium">
                                                ${g.questionCount}
                                            </td>
                                            <td class="text-sm text-muted">
                                                ${g.createdAt}
                                            </td>
                                            <td>
                                                <div class="flex items-center gap-2 justify-center">
                                                    <a href="${pageContext.request.contextPath}/admin/question-groups?action=detail&id=${g.groupId}"
                                                        class="btn btn-sm btn-ghost text-primary" title="Xem chi tiết">
                                                        <i data-lucide="eye"></i>
                                                    </a>
                                                    <a href="${pageContext.request.contextPath}/admin/question-groups?action=edit&id=${g.groupId}"
                                                        class="btn btn-sm btn-ghost" title="Sửa">
                                                        <i data-lucide="edit-2"></i>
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
        </main>
    </div>
    <script>
        lucide.createIcons();
    </script>
</body>

</html>
                    <html lang="vi">

                    <head>
                        <meta charset="UTF-8">
                        <meta name="viewport" content="width=device-width, initial-scale=1.0">
                        <title>Quản lý Bộ Câu Hỏi - Admin</title>
                        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                        <script src="https://unpkg.com/lucide@latest"></script>
                    </head>

                    <body class="bg-neutral-light">
                        <div class="admin-layout">
                            <jsp:include page="/admin/includes/sidebar.jsp" />

                            <main class="main-content">
                                <header class="top-header">
                                    <h1 class="page-title">Bộ Câu Hỏi (Question Sets)</h1>
                                    <div class="user-menu">
                                        <span class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
                                    </div>
                                </header>

                                <div class="content-area">
                                    <div class="page-header">
                                        <div>
                                            <h2 class="text-xl font-semibold">Danh sách Bộ câu hỏi</h2>
                                            <p class="text-sm text-muted">Quản lý các nhóm câu hỏi theo chủ đề</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/question-groups?action=new"
                                            class="btn btn-primary">
                                            <i data-lucide="plus"></i> Tạo bộ mới
                                        </a>
                                    </div>

                                    <!-- Filter -->
                                    <div class="filter-bar mb-6">
                                        <form action="${pageContext.request.contextPath}/admin/question-groups"
                                            method="get" class="flex items-end gap-4 w-full">
                                            <input type="hidden" name="action" value="list">
                                            <div class="form-group flex-1 max-w-md">
                                                <label class="form-label">Chọn môn học</label>
                                                <select name="subjectId" class="form-select"
                                                    onchange="this.form.submit()">
                                                    <option value="0">-- Chọn môn học để xem --</option>
                                                    <c:forEach var="s" items="${subjects}">
                                                        <option value="${s.subjectId}" ${selectedSubjectId==s.subjectId
                                                            ? 'selected' : '' }>
                                                            ${s.subjectCode} - ${s.subjectName}
                                                        </option>
                                                    </c:forEach>
                                                </select>
                                            </div>
                                        </form>
                                    </div>

                                    <!-- List -->
                                    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                                        <c:choose>
                                            <c:when test="${empty groups && selectedSubjectId > 0}">
                                                <div class="col-span-full empty-state">
                                                    <div class="empty-icon"><i data-lucide="inbox"></i></div>
                                                    <h3>Chưa có bộ câu hỏi nào</h3>
                                                    <p>Hãy tạo bộ câu hỏi đầu tiên cho môn học này</p>
                                                </div>
                                            </c:when>
                                            <c:when test="${selectedSubjectId == null || selectedSubjectId == 0}">
                                                <div class="col-span-full empty-state">
                                                    <div class="empty-icon"><i data-lucide="book-open"></i></div>
                                                    <h3>Vui lòng chọn môn học</h3>
                                                    <p>Chọn một môn học để xem danh sách bộ câu hỏi</p>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <c:forEach var="g" items="${groups}">
                                                    <div class="card hover:shadow-md transition-shadow cursor-pointer relative group"
                                                        onclick="window.location.href='${pageContext.request.contextPath}/admin/question-groups?action=detail&id=${g.groupId}'">
                                                        <div class="card-body">
                                                            <div class="flex justify-between items-start mb-2">
                                                                <div
                                                                    class="badge badge-primary bg-indigo-50 text-indigo-600 border-indigo-100">
                                                                    <i data-lucide="layers" class="w-3 h-3 mr-1"></i>
                                                                    GROUP #${g.groupId}
                                                                </div>
                                                                <!-- Actions dropdown or simple edit link could go here, for now using whole card click -->
                                                            </div>
                                                            <h3
                                                                class="font-semibold text-lg mb-1 group-hover:text-primary transition-colors">
                                                                ${g.title}</h3>
                                                            <p class="text-sm text-muted line-clamp-2 mb-4">
                                                                ${g.contentText}</p>

                                                            <div
                                                                class="flex items-center text-xs text-muted border-t pt-3 mt-auto">
                                                                <i data-lucide="calendar" class="w-3 h-3 mr-1"></i>
                                                                <span class="mr-3">Created: ${g.createdAt}</span>
                                                            </div>
                                                        </div>

                                                        <!-- Edit Btn -->
                                                        <div
                                                            class="absolute top-4 right-4 opacity-0 group-hover:opacity-100 transition-opacity">
                                                            <a href="${pageContext.request.contextPath}/admin/question-groups?action=edit&id=${g.groupId}"
                                                                class="p-2 bg-white rounded-full shadow-sm border hover:bg-neutral-50"
                                                                onclick="event.stopPropagation()">
                                                                <i data-lucide="edit-2"
                                                                    class="w-4 h-4 text-neutral-600"></i>
                                                            </a>
                                                        </div>
                                                    </div>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </main>
                        </div>
                        <script>
                            lucide.createIcons();
                        </script>
                    </body>

                    </html>