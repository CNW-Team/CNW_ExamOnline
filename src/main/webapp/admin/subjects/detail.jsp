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
                        <title>Chi tiết môn học - Admin</title>
                        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                        <script src="https://unpkg.com/lucide@latest"></script>
                    </head>

                    <body class="bg-neutral-light">
                        <div class="admin-layout">
                            <jsp:include page="/admin/includes/sidebar.jsp" />

                            <main class="main-content">
                                <header class="top-header">
                                    <div class="flex items-center gap-4">
                                        <a href="${pageContext.request.contextPath}/admin/questions"
                                            class="btn btn-ghost">
                                            <i data-lucide="arrow-left"></i>
                                        </a>
                                        <h1 class="page-title">Chi tiết môn học</h1>
                                    </div>
                                    <div class="user-menu">
                                        <span class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
                                    </div>
                                </header>

                                <div class="content-area">
                                    <!-- Subject Info Card -->
                                    <div class="card mb-8">
                                        <div class="card-body">
                                            <div class="flex justify-between items-start">
                                                <div>
                                                    <div class="flex items-center gap-3 mb-2">
                                                        <h2 class="text-2xl font-bold text-neutral-800">
                                                            ${subject.subjectName}</h2>
                                                        <span
                                                            class="badge ${subject.status == 'ACTIVE' ? 'badge-success' : 'badge-neutral'}">
                                                            ${subject.status == 'ACTIVE' ? 'Hoạt động' : 'Đã ẩn'}
                                                        </span>
                                                    </div>
                                                    <p
                                                        class="text-muted font-mono bg-neutral-100 inline-block px-2 py-1 rounded text-sm mb-3">
                                                        Code: ${subject.subjectCode}
                                                    </p>
                                                    <p class="text-neutral-600 max-w-2xl">
                                                        ${empty subject.description ? 'Chưa có mô tả' :
                                                        subject.description}
                                                    </p>
                                                </div>
                                                <div class="flex gap-2">
                                                    <a href="${pageContext.request.contextPath}/admin/subjects?action=edit&id=${subject.subjectId}"
                                                        class="btn btn-outline-primary">
                                                        <i data-lucide="edit-2"></i> Chỉnh sửa
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Question Groups Section -->
                                    <div class="page-header">
                                        <div>
                                            <h3 class="text-xl font-semibold">Danh sách Bộ câu hỏi (Question Sets)</h3>
                                            <p class="text-sm text-muted">Các nhóm/chương/đoạn trích dẫn thuộc môn học
                                                này</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/question-groups?action=new&subjectId=${subject.subjectId}"
                                            class="btn btn-primary">
                                            <i data-lucide="plus"></i> Thêm bộ câu hỏi
                                        </a>
                                    </div>

                                    <div
                                        class="table-container bg-white rounded-xl border border-neutral-200 shadow-sm overflow-hidden">
                                        <table class="table w-full">
                                            <thead class="bg-neutral-50 border-b border-neutral-200">
                                                <tr>
                                                    <th
                                                        class="px-6 py-3 text-left text-xs font-medium text-neutral-500 uppercase tracking-wider">
                                                        #</th>
                                                    <th
                                                        class="px-6 py-3 text-left text-xs font-medium text-neutral-500 uppercase tracking-wider">
                                                        Tên bộ câu hỏi</th>
                                                    <th
                                                        class="px-6 py-3 text-left text-xs font-medium text-neutral-500 uppercase tracking-wider">
                                                        Mô tả</th>
                                                    <th
                                                        class="px-6 py-3 text-center text-xs font-medium text-neutral-500 uppercase tracking-wider">
                                                        Số câu hỏi</th>
                                                    <th
                                                        class="px-6 py-3 text-left text-xs font-medium text-neutral-500 uppercase tracking-wider">
                                                        Ngày tạo</th>
                                                    <th
                                                        class="px-6 py-3 text-center text-xs font-medium text-neutral-500 uppercase tracking-wider">
                                                        Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody class="divide-y divide-neutral-200">
                                                <c:choose>
                                                    <c:when test="${empty groups}">
                                                        <tr>
                                                            <td colspan="6" class="px-6 py-12 text-center">
                                                                <div
                                                                    class="flex flex-col items-center justify-center text-neutral-400">
                                                                    <i data-lucide="layers"
                                                                        class="w-12 h-12 mb-3 opacity-50"></i>
                                                                    <h3
                                                                        class="text-lg font-medium text-neutral-900 mb-1">
                                                                        Chưa có bộ câu hỏi nào</h3>
                                                                    <p class="text-sm mb-4">Tạo bộ câu hỏi để nhóm các
                                                                        câu hỏi lại với nhau</p>
                                                                    <a href="${pageContext.request.contextPath}/admin/question-groups?action=new&subjectId=${subject.subjectId}"
                                                                        class="text-primary hover:underline font-medium">
                                                                        + Tạo bộ câu hỏi mới
                                                                    </a>
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:forEach var="g" items="${groups}" varStatus="loop">
                                                            <tr class="hover:bg-neutral-50 transition-colors">
                                                                <td
                                                                    class="px-6 py-4 whitespace-nowrap text-sm text-neutral-500">
                                                                    ${loop.index + 1}</td>
                                                                <td class="px-6 py-4 whitespace-nowrap">
                                                                    <a href="${pageContext.request.contextPath}/admin/question-groups?action=detail&id=${g.groupId}"
                                                                        class="text-sm font-medium text-neutral-900 hover:text-primary flex items-center gap-2">
                                                                        <i data-lucide="folder"
                                                                            class="w-4 h-4 text-neutral-400"></i>
                                                                        ${g.title}
                                                                    </a>
                                                                </td>
                                                                <td class="px-6 py-4">
                                                                    <p class="text-sm text-neutral-600 line-clamp-1 max-w-xs"
                                                                        title="${g.contentText}">
                                                                        ${empty g.contentText ? '-' : g.contentText}
                                                                    </p>
                                                                </td>
                                                                <td class="px-6 py-4 whitespace-nowrap text-center">
                                                                    <span
                                                                        class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                                                                        ${g.questionCount}
                                                                    </span>
                                                                </td>
                                                                <td
                                                                    class="px-6 py-4 whitespace-nowrap text-sm text-neutral-500">
                                                                    ${g.createdAt}
                                                                </td>
                                                                <td class="px-6 py-4 whitespace-nowrap text-center">
                                                                    <div class="flex items-center justify-center gap-2">
                                                                        <a href="${pageContext.request.contextPath}/admin/question-groups?action=detail&id=${g.groupId}"
                                                                            class="p-1 text-primary hover:bg-primary/10 rounded-md transition-colors"
                                                                            title="Xem chi tiết">
                                                                            <i data-lucide="eye" class="w-4 h-4"></i>
                                                                        </a>
                                                                        <a href="${pageContext.request.contextPath}/admin/question-groups?action=edit&id=${g.groupId}"
                                                                            class="p-1 text-neutral-600 hover:bg-neutral-100 rounded-md transition-colors"
                                                                            title="Sửa">
                                                                            <i data-lucide="edit-2" class="w-4 h-4"></i>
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