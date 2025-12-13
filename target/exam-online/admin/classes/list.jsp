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
                        <title>Quản lý Lớp học - Admin</title>
                        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                        <script src="https://unpkg.com/lucide@latest"></script>
                    </head>

                    <body class="bg-neutral-light">
                        <div class="admin-layout">
                            <!-- Sidebar -->
                            <aside class="sidebar" id="sidebar">
                                <div class="sidebar-header">
                                    <a href="${pageContext.request.contextPath}/admin/dashboard" class="sidebar-logo">
                                        <i data-lucide="graduation-cap"></i>
                                        <div>
                                            <div>ExamOnline</div>
                                            <span>Admin Panel</span>
                                        </div>
                                    </a>
                                </div>

                                <nav class="sidebar-nav">
                                    <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="layout-dashboard"></i></span>
                                        Dashboard
                                    </a>

                                    <div class="nav-section-title">Quản lý Đào tạo</div>

                                    <a href="${pageContext.request.contextPath}/admin/subjects" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="book-open"></i></span>
                                        Môn học
                                    </a>

                                    <a href="${pageContext.request.contextPath}/admin/classes" class="nav-item active">
                                        <span class="nav-icon"><i data-lucide="users"></i></span>
                                        Lớp học
                                    </a>

                                    <a href="${pageContext.request.contextPath}/admin/students" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="user-check"></i></span>
                                        Sinh viên
                                    </a>

                                    <div class="nav-section-title">Ngân hàng Câu hỏi</div>

                                    <a href="${pageContext.request.contextPath}/admin/questions" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="help-circle"></i></span>
                                        Câu hỏi
                                    </a>

                                    <div class="nav-section-title">Tổ chức Thi</div>

                                    <a href="${pageContext.request.contextPath}/admin/exams" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="file-text"></i></span>
                                        Đề thi
                                    </a>

                                    <a href="${pageContext.request.contextPath}/admin/results" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="bar-chart-2"></i></span>
                                        Kết quả thi
                                    </a>
                                </nav>

                                <div class="p-4 border-t" style="border-color: rgba(255,255,255,0.1);">
                                    <a href="${pageContext.request.contextPath}/logout" class="nav-item"
                                        style="color: #ff6b6b;">
                                        <span class="nav-icon"><i data-lucide="log-out"></i></span>
                                        Đăng xuất
                                    </a>
                                </div>
                            </aside>

                            <!-- Main Content -->
                            <main class="main-content">
                                <header class="top-header">
                                    <h1 class="page-title">Quản lý Lớp học</h1>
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
                                    <!-- Alerts -->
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

                                    <!-- Page Header -->
                                    <div class="page-header">
                                        <div>
                                            <h2 class="text-xl font-semibold">Danh sách lớp học</h2>
                                            <p class="text-sm text-muted">Quản lý các lớp học và khóa học</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/classes?action=new"
                                            class="btn btn-primary">
                                            <i data-lucide="plus"></i> Thêm lớp học
                                        </a>
                                    </div>

                                    <!-- Search -->
                                    <div class="filter-bar">
                                        <form action="${pageContext.request.contextPath}/admin/classes" method="get"
                                            class="search-box">
                                            <span class="search-icon"><i data-lucide="search"></i></span>
                                            <input type="text" name="keyword" value="${keyword}" class="form-input"
                                                placeholder="Tìm theo mã lớp, tên lớp hoặc khoa...">
                                        </form>
                                    </div>

                                    <!-- Table -->
                                    <div class="table-container">
                                        <table class="table">
                                            <thead>
                                                <tr>
                                                    <th style="width: 50px;">#</th>
                                                    <th style="width: 120px;">Mã lớp</th>
                                                    <th>Tên lớp</th>
                                                    <th>Khoa</th>
                                                    <th style="width: 80px;">Khóa</th>
                                                    <th style="width: 100px;">Sinh viên</th>
                                                    <th style="width: 100px;">Trạng thái</th>
                                                    <th style="width: 120px;">Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${empty classes}">
                                                        <tr>
                                                            <td colspan="8">
                                                                <div class="empty-state">
                                                                    <div class="empty-icon"><i data-lucide="inbox"></i>
                                                                    </div>
                                                                    <h3>Chưa có lớp học nào</h3>
                                                                    <p>Bắt đầu bằng cách thêm lớp học mới</p>
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:forEach var="cls" items="${classes}" varStatus="loop">
                                                            <tr>
                                                                <td class="text-muted">${loop.index + 1}</td>
                                                                <td>
                                                                    <span
                                                                        class="font-medium text-primary">${cls.classCode}</span>
                                                                </td>
                                                                <td>
                                                                    <div class="font-medium">${cls.className}</div>
                                                                </td>
                                                                <td class="text-muted">
                                                                    ${not empty cls.department ? cls.department : '-'}
                                                                </td>
                                                                <td class="text-center">
                                                                    ${not empty cls.courseYear ? cls.courseYear : '-'}
                                                                </td>
                                                                <td class="text-center">
                                                                    <span
                                                                        class="badge badge-primary">${cls.studentCount}
                                                                        SV</span>
                                                                </td>
                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${cls.status == 'ACTIVE'}">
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
                                                                        <a href="${pageContext.request.contextPath}/admin/students?classId=${cls.classId}"
                                                                            class="btn btn-sm btn-ghost"
                                                                            title="Xem sinh viên">
                                                                            <i data-lucide="users"></i>
                                                                        </a>
                                                                        <a href="${pageContext.request.contextPath}/admin/classes?action=edit&id=${cls.classId}"
                                                                            class="btn btn-sm btn-ghost" title="Sửa">
                                                                            <i data-lucide="edit-2"></i>
                                                                        </a>
                                                                        <button type="button"
                                                                            class="btn btn-sm btn-ghost text-danger"
                                                                            onclick="confirmDelete(${cls.classId}, '${cls.className}')"
                                                                            title="Xóa">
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

                                    <div class="mt-4 text-sm text-muted">
                                        Tổng cộng: <strong>${fn:length(classes)}</strong> lớp học
                                    </div>
                                </div>
                            </main>
                        </div>

                        <!-- Delete Modal -->
                        <div class="modal-overlay" id="deleteModal">
                            <div class="modal">
                                <div class="modal-header">
                                    <h3 class="modal-title">Xác nhận xóa</h3>
                                    <button class="modal-close" onclick="closeModal()">&times;</button>
                                </div>
                                <div class="modal-body">
                                    <p>Bạn có chắc chắn muốn xóa lớp <strong id="deleteClassName"></strong>?</p>
                                </div>
                                <div class="modal-footer">
                                    <button class="btn btn-ghost" onclick="closeModal()">Hủy</button>
                                    <a href="#" id="deleteLink" class="btn btn-danger">Xóa</a>
                                </div>
                            </div>
                        </div>

                        <script>
                            lucide.createIcons();

                            function confirmDelete(id, name) {
                                document.getElementById('deleteClassName').textContent = name;
                                document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/classes?action=delete&id=' + id;
                                document.getElementById('deleteModal').classList.add('active');
                            }

                            function closeModal() {
                                document.getElementById('deleteModal').classList.remove('active');
                            }

                            document.getElementById('deleteModal').addEventListener('click', function (e) {
                                if (e.target === this) closeModal();
                            });
                        </script>
                    </body>

                    </html>