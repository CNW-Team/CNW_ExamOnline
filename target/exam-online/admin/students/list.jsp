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
                        <title>Quản lý Sinh viên - Admin</title>
                        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                        <script src="https://unpkg.com/lucide@latest"></script>
                    </head>

                    <body class="bg-neutral-light">
                        <div class="admin-layout">
                            <aside class="sidebar">
                                <div class="sidebar-header">
                                    <a href="${pageContext.request.contextPath}/admin/dashboard" class="sidebar-logo">
                                        <i data-lucide="graduation-cap"></i>
                                        <div>
                                            <div>ExamOnline</div><span>Admin Panel</span>
                                        </div>
                                    </a>
                                </div>
                                <nav class="sidebar-nav">
                                    <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="layout-dashboard"></i></span> Dashboard
                                    </a>
                                    <div class="nav-section-title">Quản lý Đào tạo</div>
                                    <a href="${pageContext.request.contextPath}/admin/subjects" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="book-open"></i></span> Môn học
                                    </a>
                                    <a href="${pageContext.request.contextPath}/admin/classes" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="users"></i></span> Lớp học
                                    </a>
                                    <a href="${pageContext.request.contextPath}/admin/students" class="nav-item active">
                                        <span class="nav-icon"><i data-lucide="user-check"></i></span> Sinh viên
                                    </a>
                                    <div class="nav-section-title">Ngân hàng Câu hỏi</div>
                                    <a href="${pageContext.request.contextPath}/admin/questions" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="help-circle"></i></span> Câu hỏi
                                    </a>
                                    <div class="nav-section-title">Tổ chức Thi</div>
                                    <a href="${pageContext.request.contextPath}/admin/exams" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="file-text"></i></span> Đề thi
                                    </a>
                                </nav>
                                <div class="p-4 border-t" style="border-color: rgba(255,255,255,0.1);">
                                    <a href="${pageContext.request.contextPath}/logout" class="nav-item"
                                        style="color: #ff6b6b;">
                                        <span class="nav-icon"><i data-lucide="log-out"></i></span> Đăng xuất
                                    </a>
                                </div>
                            </aside>

                            <main class="main-content">
                                <header class="top-header">
                                    <h1 class="page-title">
                                        Quản lý Sinh viên
                                        <c:if test="${not empty selectedClass}">
                                            <span class="text-secondary font-normal text-base ml-2">-
                                                ${selectedClass.className}</span>
                                        </c:if>
                                    </h1>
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
                                    <c:if test="${not empty sessionScope.successMessage}">
                                        <div class="alert alert-success flex items-center gap-2 mb-4">
                                            <i data-lucide="check-circle"></i> ${sessionScope.successMessage}
                                        </div>
                                        <c:remove var="successMessage" scope="session" />
                                    </c:if>
                                    <c:if test="${not empty sessionScope.errorMessage}">
                                        <div class="alert alert-danger flex items-center gap-2 mb-4">
                                            <i data-lucide="alert-circle"></i> ${sessionScope.errorMessage}
                                        </div>
                                        <c:remove var="errorMessage" scope="session" />
                                    </c:if>

                                    <div class="page-header">
                                        <div>
                                            <h2 class="text-xl font-semibold">Danh sách sinh viên</h2>
                                            <p class="text-sm text-muted">Quản lý tài khoản sinh viên trong hệ thống</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/students?action=new"
                                            class="btn btn-primary">
                                            <i data-lucide="plus"></i> Thêm sinh viên
                                        </a>
                                    </div>

                                    <!-- Filter Bar -->
                                    <div class="filter-bar">
                                        <form action="${pageContext.request.contextPath}/admin/students" method="get"
                                            class="search-box">
                                            <span class="search-icon"><i data-lucide="search"></i></span>
                                            <input type="text" name="keyword" value="${keyword}" class="form-input"
                                                placeholder="Tìm theo mã SV, họ tên, email...">
                                        </form>
                                        <select class="form-select" style="width: 200px;"
                                            onchange="filterByClass(this.value)">
                                            <option value="">Tất cả lớp</option>
                                            <c:forEach var="cls" items="${classList}">
                                                <option value="${cls.classId}" ${selectedClass.classId==cls.classId
                                                    ? 'selected' : '' }>
                                                    ${cls.className}
                                                </option>
                                            </c:forEach>
                                        </select>
                                    </div>

                                    <!-- Table -->
                                    <div class="table-container">
                                        <table class="table">
                                            <thead>
                                                <tr>
                                                    <th style="width: 50px;">#</th>
                                                    <th style="width: 100px;">Mã SV</th>
                                                    <th>Họ và tên</th>
                                                    <th>Email</th>
                                                    <th>Lớp</th>
                                                    <th style="width: 100px;">Trạng thái</th>
                                                    <th style="width: 150px;">Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${empty students}">
                                                        <tr>
                                                            <td colspan="7">
                                                                <div class="empty-state">
                                                                    <div class="empty-icon"><i data-lucide="users"></i>
                                                                    </div>
                                                                    <h3>Chưa có sinh viên nào</h3>
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:forEach var="student" items="${students}" varStatus="loop">
                                                            <tr>
                                                                <td class="text-muted">${loop.index + 1}</td>
                                                                <td><span
                                                                        class="font-medium text-primary">${student.studentCode}</span>
                                                                </td>
                                                                <td>
                                                                    <div class="flex items-center gap-2">
                                                                        <div class="user-avatar"
                                                                            style="width: 32px; height: 32px; font-size: 0.75rem;">
                                                                            ${fn:substring(student.fullName, 0, 1)}
                                                                        </div>
                                                                        <div class="font-medium">${student.fullName}
                                                                        </div>
                                                                    </div>
                                                                </td>
                                                                <td class="text-muted">${not empty student.email ?
                                                                    student.email : '-'}</td>
                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${not empty student.className}">
                                                                            <span
                                                                                class="badge badge-primary">${student.className}</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="text-neutral">Chưa xếp
                                                                                lớp</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>
                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${student.status == 'ACTIVE'}">
                                                                            <span class="badge badge-success">Hoạt
                                                                                động</span>
                                                                        </c:when>
                                                                        <c:when test="${student.status == 'BANNED'}">
                                                                            <span class="badge badge-danger">Bị
                                                                                khóa</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span
                                                                                class="badge badge-neutral">${student.status}</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>
                                                                <td>
                                                                    <div class="flex items-center gap-1">
                                                                        <a href="${pageContext.request.contextPath}/admin/students?action=edit&id=${student.userId}"
                                                                            class="btn btn-sm btn-ghost" title="Sửa">
                                                                            <i data-lucide="edit-2"></i>
                                                                        </a>
                                                                        <c:choose>
                                                                            <c:when
                                                                                test="${student.status == 'BANNED'}">
                                                                                <a href="${pageContext.request.contextPath}/admin/students?action=unban&id=${student.userId}"
                                                                                    class="btn btn-sm btn-ghost text-success"
                                                                                    title="Mở khóa">
                                                                                    <i data-lucide="unlock"></i>
                                                                                </a>
                                                                            </c:when>
                                                                            <c:otherwise>
                                                                                <a href="${pageContext.request.contextPath}/admin/students?action=ban&id=${student.userId}"
                                                                                    class="btn btn-sm btn-ghost text-warning"
                                                                                    title="Khóa">
                                                                                    <i data-lucide="lock"></i>
                                                                                </a>
                                                                            </c:otherwise>
                                                                        </c:choose>
                                                                        <button type="button"
                                                                            class="btn btn-sm btn-ghost text-secondary"
                                                                            onclick="confirmResetPassword(${student.userId}, '${student.studentCode}')"
                                                                            title="Reset mật khẩu">
                                                                            <i data-lucide="key"></i>
                                                                        </button>
                                                                        <button type="button"
                                                                            class="btn btn-sm btn-ghost text-danger"
                                                                            onclick="confirmDelete(${student.userId}, '${student.fullName}')"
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
                                        Tổng cộng: <strong>${fn:length(students)}</strong> sinh viên
                                    </div>
                                </div>
                            </main>
                        </div>

                        <!-- Delete Modal -->
                        <div class="modal-overlay" id="deleteModal">
                            <div class="modal">
                                <div class="modal-header">
                                    <h3 class="modal-title">Xác nhận xóa</h3>
                                    <button class="modal-close" onclick="closeModal('deleteModal')">&times;</button>
                                </div>
                                <div class="modal-body">
                                    <p>Bạn có chắc chắn muốn xóa sinh viên <strong id="deleteStudentName"></strong>?</p>
                                </div>
                                <div class="modal-footer">
                                    <button class="btn btn-ghost" onclick="closeModal('deleteModal')">Hủy</button>
                                    <a href="#" id="deleteLink" class="btn btn-danger">Xóa</a>
                                </div>
                            </div>
                        </div>

                        <!-- Reset Password Modal -->
                        <div class="modal-overlay" id="resetModal">
                            <div class="modal">
                                <div class="modal-header">
                                    <h3 class="modal-title">Reset mật khẩu</h3>
                                    <button class="modal-close" onclick="closeModal('resetModal')">&times;</button>
                                </div>
                                <div class="modal-body">
                                    <p>Reset mật khẩu về mã sinh viên: <strong id="resetStudentCode"></strong>?</p>
                                </div>
                                <div class="modal-footer">
                                    <button class="btn btn-ghost" onclick="closeModal('resetModal')">Hủy</button>
                                    <a href="#" id="resetLink" class="btn btn-primary">Reset</a>
                                </div>
                            </div>
                        </div>

                        <script>
                            lucide.createIcons();

                            function filterByClass(classId) {
                                if (classId) {
                                    window.location.href = '${pageContext.request.contextPath}/admin/students?classId=' + classId;
                                } else {
                                    window.location.href = '${pageContext.request.contextPath}/admin/students';
                                }
                            }

                            function confirmDelete(id, name) {
                                document.getElementById('deleteStudentName').textContent = name;
                                document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/students?action=delete&id=' + id;
                                document.getElementById('deleteModal').classList.add('active');
                            }

                            function confirmResetPassword(id, code) {
                                document.getElementById('resetStudentCode').textContent = code;
                                document.getElementById('resetLink').href = '${pageContext.request.contextPath}/admin/students?action=resetPassword&id=' + id;
                                document.getElementById('resetModal').classList.add('active');
                            }

                            function closeModal(modalId) {
                                document.getElementById(modalId).classList.remove('active');
                            }

                            document.querySelectorAll('.modal-overlay').forEach(function (modal) {
                                modal.addEventListener('click', function (e) {
                                    if (e.target === this) closeModal(this.id);
                                });
                            });
                        </script>
                    </body>

                    </html>