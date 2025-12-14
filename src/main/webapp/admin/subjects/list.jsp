<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
            <%@ page isELIgnored="false" %>
                <% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath()
                    + "/index.jsp" ); return; } com.exam.model.User currentUser=(com.exam.model.User)
                    session.getAttribute("currentUser"); if (!"ADMIN".equals(currentUser.getRole())) {
                    response.sendRedirect(request.getContextPath() + "/home.jsp" ); return; } %>
                    <!DOCTYPE html>
                    <html lang="vi">

                    <head>
                        <meta charset="UTF-8">
                        <meta name="viewport" content="width=device-width, initial-scale=1.0">
                        <title>Quản lý Môn học - Admin</title>
                        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                        <script src="https://unpkg.com/lucide@latest"></script>
                    </head>

                    <body class="bg-neutral-light">
                        <div class="admin-layout">
                            <!-- Sidebar -->
                            <!-- Sidebar -->
                            <jsp:include page="/admin/includes/sidebar.jsp" />

                            <!-- Main Content -->
                            <main class="main-content">
                                <header class="top-header">
                                    <h1 class="page-title">Quản lý Môn học</h1>
                                    <div class="user-menu">
                                        <div class="flex items-center gap-2">
                                            <div class="user-avatar">
                                                <c:out
                                                    value="${fn:substring(sessionScope.currentUser.fullName, 0, 1)}" />
                                            </div>
                                            <span
                                                class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
                                        </div>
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

                                    <!-- Page Header with Actions -->
                                    <div class="page-header">
                                        <div>
                                            <h2 class="text-xl font-semibold">Danh sách môn học</h2>
                                            <p class="text-sm text-muted">Quản lý các môn học trong hệ thống</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/subjects?action=new"
                                            class="btn btn-primary">
                                            <i data-lucide="plus"></i> Thêm môn học
                                        </a>
                                    </div>

                                    <div class="filter-bar">
                                        <form action="${pageContext.request.contextPath}/admin/subjects" method="get"
                                            class="flex gap-3 flex-wrap items-center">
                                            <div class="search-box flex-1 min-w-[250px]">
                                                <span class="search-icon"><i data-lucide="search"></i></span>
                                                <input type="text" name="keyword" value="${keyword}" class="form-input"
                                                    placeholder="Tìm theo mã hoặc tên môn học...">
                                            </div>
                                            <button type="submit" class="btn btn-primary">
                                                <i data-lucide="search"></i> Tìm kiếm
                                            </button>
                                        </form>
                                    </div>

                                    <!-- Subjects Table -->
                                    <div class="table-container">
                                        <table class="table">
                                            <thead>
                                                <tr>
                                                    <th style="width: 60px;">#</th>
                                                    <th style="width: 120px;">Mã môn</th>
                                                    <th>Tên môn học</th>
                                                    <th>Mô tả</th>
                                                    <th style="width: 100px;">Trạng thái</th>
                                                    <th style="width: 120px;">Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${empty subjects}">
                                                        <tr>
                                                            <td colspan="6">
                                                                <div class="empty-state">
                                                                    <div class="empty-icon"><i data-lucide="inbox"></i>
                                                                    </div>
                                                                    <h3>Chưa có môn học nào</h3>
                                                                    <p>Bắt đầu bằng cách thêm môn học mới</p>
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:forEach var="subject" items="${subjects}" varStatus="loop">
                                                            <tr>
                                                                <td class="text-muted">${loop.index + 1}</td>
                                                                <td>
                                                                    <span
                                                                        class="font-medium text-primary">${subject.subjectCode}</span>
                                                                </td>
                                                                <td>
                                                                    <div class="font-medium">${subject.subjectName}
                                                                    </div>
                                                                </td>
                                                                <td class="text-muted">
                                                                    <c:choose>
                                                                        <c:when test="${not empty subject.description}">
                                                                            ${fn:substring(subject.description, 0,
                                                                            50)}${fn:length(subject.description) > 50 ?
                                                                            '...' : ''}
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="text-neutral">-</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>
                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${subject.status == 'ACTIVE'}">
                                                                            <span class="badge badge-success">Hoạt
                                                                                động</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="badge badge-neutral">Tạm
                                                                                ẩn</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>
                                                                <td>
                                                                    <div class="flex items-center gap-1">
                                                                        <a href="${pageContext.request.contextPath}/admin/subjects?action=edit&id=${subject.subjectId}"
                                                                            class="btn btn-sm btn-ghost" title="Sửa">
                                                                            <i data-lucide="edit-2"></i>
                                                                        </a>
                                                                        <a href="${pageContext.request.contextPath}/admin/questions?subjectId=${subject.subjectId}"
                                                                            class="btn btn-sm btn-ghost text-primary"
                                                                            title="Quản lý câu hỏi">
                                                                            <i data-lucide="list"></i>
                                                                        </a>
                                                                        <button type="button"
                                                                            class="btn btn-sm btn-ghost text-danger"
                                                                            data-id="${subject.subjectId}"
                                                                            data-name="${subject.subjectName}"
                                                                            onclick="confirmDelete(this)" title="Xóa">
                                                                            <i data-lucide="trash-2"></i>
                                                                        </button>
                                                                    </div>
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>

                                    <!-- Stats Footer -->
                                    <div class="mt-4 text-sm text-muted">
                                        Tổng cộng: <strong>${fn:length(subjects)}</strong> môn học
                                    </div>
                                </div>
                            </main>
                        </div>

                        <!-- Delete Confirmation Modal -->
                        <div class="modal-overlay" id="deleteModal">
                            <div class="modal-content">
                                <div class="modal-header">
                                    <h3 class="modal-title">Xác nhận xóa</h3>
                                    <button class="modal-close" onclick="closeModal()">&times;</button>
                                </div>
                                <div class="modal-body">
                                    <p>Bạn có chắc chắn muốn xóa môn học <strong id="deleteSubjectName"></strong>?</p>
                                    <p class="text-sm text-muted mt-2">Hành động này sẽ chuyển môn học sang trạng thái
                                        ẩn.</p>
                                </div>
                                <div class="modal-footer">
                                    <button class="btn btn-ghost" onclick="closeModal()">Hủy</button>
                                    <a href="#" id="deleteLink" class="btn btn-danger">Xóa</a>
                                </div>
                            </div>
                        </div>

                        <script>
                            lucide.createIcons();

                            function confirmDelete(btn) {
                                const id = btn.getAttribute('data-id');
                                const name = btn.getAttribute('data-name');
                                document.getElementById('deleteSubjectName').textContent = name;
                                document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/subjects?action=delete&id=' + id;
                                document.getElementById('deleteModal').classList.add('active');
                            }

                            function closeModal() {
                                document.getElementById('deleteModal').classList.remove('active');
                            }

                            // Close modal on outside click
                            document.getElementById('deleteModal').addEventListener('click', function (e) {
                                if (e.target === this) closeModal();
                            });
                        </script>
                    </body>

                    </html>