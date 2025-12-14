<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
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
    <title>${isEdit ? 'Cập nhật' : 'Tạo mới'} Bộ Câu Hỏi - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>
<body class="bg-neutral-light">
    <div class="admin-layout">
        <jsp:include page="/admin/includes/sidebar.jsp" />

        <main class="main-content">
            <header class="top-header">
                <h1 class="page-title">${isEdit ? 'Cập nhật' : 'Tạo mới'} Bộ Câu Hỏi</h1>
            </header>

            <div class="content-area max-w-2xl mx-auto">
                <a href="${pageContext.request.contextPath}/admin/question-groups" class="flex items-center text-sm text-muted hover:text-primary mb-4">
                    <i data-lucide="arrow-left" class="w-4 h-4 mr-1"></i> Quay lại danh sách
                </a>

                <c:if test="${not empty sessionScope.errorMessage}">
                    <div class="alert alert-danger mb-4">
                        <i data-lucide="alert-circle"></i> ${sessionScope.errorMessage}
                    </div>
                    <c:remove var="errorMessage" scope="session" />
                </c:if>

                <div class="card">
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/admin/question-groups" method="post">
                            <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
                            <c:if test="${isEdit}">
                                <input type="hidden" name="groupId" value="${group.groupId}">
                            </c:if>

                            <div class="form-group mb-4">
                                <label class="form-label">Môn học <span class="text-danger">*</span></label>
                                <select name="subjectId" class="form-select" required ${isEdit ? 'disabled' : ''}>
                                    <option value="">-- Chọn môn học --</option>
                                    <c:forEach var="s" items="${subjects}">
                                        <option value="${s.subjectId}" 
                                            ${group.subjectId == s.subjectId ? 'selected' : ''}>
                                            ${s.subjectCode} - ${s.subjectName}
                                        </option>
                                    </c:forEach>
                                </select>
                                <c:if test="${isEdit}">
                                    <input type="hidden" name="subjectId" value="${group.subjectId}">
                                </c:if>
                            </div>

                            <div class="form-group mb-4">
                                <label class="form-label">Tên bộ câu hỏi <span class="text-danger">*</span></label>
                                <input type="text" name="title" class="form-input" 
                                       value="${group.title}" required placeholder="VD: Chương 1 - Reading Comprehension">
                            </div>

                            <div class="form-group mb-6">
                                <label class="form-label">Mô tả / Nội dung</label>
                                <textarea name="description" class="form-input" rows="4" 
                                          placeholder="Mô tả chi tiết về bộ câu hỏi này...">${group.contentText}</textarea>
                            </div>

                            <div class="flex justify-end gap-3">
                                <a href="${pageContext.request.contextPath}/admin/question-groups" class="btn btn-ghost">Hủy</a>
                                <button type="submit" class="btn btn-primary">
                                    <i data-lucide="save"></i> Lưu bộ câu hỏi
                                </button>
                            </div>
                        </form>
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
