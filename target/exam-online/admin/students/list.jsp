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
                            <!-- Sidebar -->
                            <aside class="sidebar">
                                <div class="sidebar-header">
                                    <a href="${pageContext.request.contextPath}/admin/dashboard" class="sidebar-logo">
                                        <div class="logo-icon">A</div>
                                        <div>
                                            <div class="font-bold">Admin Portal</div>
                                            <span class="text-xs opacity-75">System Management</span>
                                        </div>
                                    </a>
                                </div>
                                <nav class="sidebar-nav">
                                    <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="layout-grid"></i></span> Dashboard
                                    </a>
                                    <a href="${pageContext.request.contextPath}/admin/questions" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="database"></i></span> Ngân hàng câu hỏi
                                    </a>
                                    <a href="${pageContext.request.contextPath}/admin/exams" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="file-text"></i></span> Quản lý đề thi
                                    </a>
                                    <a href="${pageContext.request.contextPath}/admin/classes" class="nav-item active">
                                        <span class="nav-icon"><i data-lucide="users"></i></span> Quản lý lớp/SV
                                    </a>
                                    <a href="${pageContext.request.contextPath}/admin/results" class="nav-item">
                                        <span class="nav-icon"><i data-lucide="bar-chart-3"></i></span> Báo cáo
                                    </a>
                                </nav>
                                <div class="sidebar-footer">
                                    <a href="${pageContext.request.contextPath}/logout" class="nav-item logout-item">
                                        <span class="nav-icon"><i data-lucide="log-out"></i></span> Đăng xuất
                                    </a>
                                </div>
                            </aside>

                            <main class="main-content">
                                <header class="top-header">
                                    <h1 class="page-title">Quản lý Sinh viên</h1>
                                    <div class="user-menu">
                                        <div class="flex items-center gap-2">
                                            <div class="user-avatar">${fn:substring(sessionScope.currentUser.fullName,
                                                0, 1)}</div>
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
                                            <p class="text-sm text-muted">Quản lý thông tin sinh viên trong hệ thống</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/students?action=new"
                                            class="btn btn-primary">
                                            <i data-lucide="plus"></i> Thêm sinh viên
                                        </a>
                                    </div>

                                    <div class="filter-bar">
                                        <form action="${pageContext.request.contextPath}/admin/students" method="get"
                                            class="flex gap-3 items-center">
                                            <div class="search-box">
                                                <span class="search-icon"><i data-lucide="search"></i></span>
                                                <input type="text" name="keyword" value="${keyword}" class="form-input"
                                                    placeholder="Tìm mã SV, tên, email...">
                                            </div>
                                            <select name="classId" class="form-select" style="width: 200px;">
                                                <option value="">Tất cả lớp</option>
                                                <c:forEach var="c" items="${classes}">
                                                    <option value="${c.classId}" ${param.classId==c.classId ? 'selected'
                                                        : '' }>${c.className}</option>
                                                </c:forEach>
                                            </select>
                                            <button type="submit" class="btn btn-primary">Lọc</button>
                                        </form>
                                    </div>

                                    <div class="table-container">
                                        <table class="table">
                                            <thead>
                                                <tr>
                                                    <th style="width: 50px;">#</th>
                                                    <th style="width: 100px;">Mã SV</th>
                                                    <th>Họ tên</th>
                                                    <th style="width: 200px;">Email</th>
                                                    <th style="width: 120px;">Số điện thoại</th>
                                                    <th style="width: 120px;">Lớp</th>
                                                    <th style="width: 100px;">Trạng thái</th>
                                                    <th style="width: 150px;">Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${empty students}">
                                                        <tr>
                                                            <td colspan="8" class="text-center text-muted py-8">Chưa có
                                                                sinh viên nào</td>
                                                        </tr>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:forEach var="student" items="${students}" varStatus="loop">
                                                            <tr>
                                                                <td class="text-muted">${loop.index + 1}</td>
                                                                <td><span
                                                                        class="font-mono font-medium">${student.studentCode}</span>
                                                                </td>
                                                                <td class="font-medium">${student.fullName}</td>
                                                                <td class="text-sm">${student.email}</td>
                                                                <td>${student.phone}</td>
                                                                <td><span
                                                                        class="badge badge-primary">${student.className}</span>
                                                                </td>
                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${student.status == 'ACTIVE'}">
                                                                            <span class="badge badge-success">Hoạt
                                                                                động</span>
                                                                        </c:when>
                                                                        <c:when test="${student.status == 'BANNED'}">
                                                                            <span class="badge badge-danger">Đã
                                                                                khóa</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="badge badge-neutral">Tạm
                                                                                ẩn</span>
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
                                                                        <a href="${pageContext.request.contextPath}/admin/students?action=resetPassword&id=${student.userId}"
                                                                            class="btn btn-sm btn-ghost"
                                                                            title="Reset mật khẩu">
                                                                            <i data-lucide="key"></i>
                                                                        </a>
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
                                    <div class="mt-4 text-sm text-muted">Tổng cộng:
                                        <strong>${fn:length(students)}</strong> sinh viên</div>
                                </div>
                            </main>
                        </div>

                        <div class="modal-overlay" id="deleteModal">
                            <div class="modal">
                                <div class="modal-header">
                                    <h3 class="modal-title">Xác nhận xóa</h3>
                                    <button class="modal-close" onclick="closeModal()">&times;</button>
                                </div>
                                <div class="modal-body">
                                    <p>Bạn có chắc chắn muốn xóa sinh viên "<span id="studentNameToDelete"></span>"?</p>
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
                                document.getElementById('studentNameToDelete').textContent = name;
                                document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/students?action=delete&id=' + id;
                                document.getElementById('deleteModal').classList.add('active');
                            }
                            function closeModal() { document.getElementById('deleteModal').classList.remove('active'); }
                        </script>
                    </body>

                    </html>