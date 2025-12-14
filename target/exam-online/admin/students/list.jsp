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
                            <jsp:include page="/admin/includes/sidebar.jsp" />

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
                                            class="flex gap-3 items-center flex-wrap">
                                            <div class="search-box flex-1 min-w-[250px]">
                                                <span class="search-icon"><i data-lucide="search"></i></span>
                                                <input type="text" name="keyword" value="${keyword}" class="form-input"
                                                    placeholder="Tìm mã SV, tên, email...">
                                            </div>
                                            <select name="classId" class="form-select w-[200px]">
                                                <option value="">Tất cả lớp</option>
                                                <c:forEach var="c" items="${classes}">
                                                    <option value="${c.classId}" ${param.classId==c.classId ? 'selected'
                                                        : '' }>${c.className}</option>
                                                </c:forEach>
                                            </select>
                                            <button type="submit" class="btn btn-primary">
                                                <i data-lucide="filter"></i> Lọc
                                            </button>
                                        </form>
                                    </div>

                                    <!-- Students Table -->
                                    <div class="card">
                                        <div class="card-body p-0">
                                            <div class="table-responsive">
                                                <table class="table">
                                                    <thead>
                                                        <tr>
                                                            <th style="width: 50px;">#</th>
                                                            <th style="width: 100px;">MSSV</th>
                                                            <th>Họ tên</th>
                                                            <th>Email</th>
                                                            <th>Lớp</th>
                                                            <th style="width: 100px;">Trạng thái</th>
                                                            <th style="width: 180px;">Thao tác</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                        <c:choose>
                                                            <c:when test="${empty students}">
                                                                <tr>
                                                                    <td colspan="7" class="text-center py-8">
                                                                        <div class="text-muted">
                                                                            <i data-lucide="inbox"
                                                                                class="w-12 h-12 mx-auto mb-2 opacity-50"></i>
                                                                            <p>Chưa có sinh viên nào</p>
                                                                        </div>
                                                                    </td>
                                                                </tr>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <c:forEach var="student" items="${students}"
                                                                    varStatus="loop">
                                                                    <tr>
                                                                        <td class="text-muted">${loop.index + 1}</td>
                                                                        <td><span
                                                                                class="font-mono font-medium">${student.studentCode}</span>
                                                                        </td>
                                                                        <td>
                                                                            <div class="flex items-center gap-2">
                                                                                <div class="user-avatar-sm">
                                                                                    ${fn:substring(student.fullName, 0,
                                                                                    1)}</div>
                                                                                <span
                                                                                    class="font-medium">${student.fullName}</span>
                                                                            </div>
                                                                        </td>
                                                                        <td class="text-muted">${student.email}</td>
                                                                        <td>
                                                                            <c:choose>
                                                                                <c:when
                                                                                    test="${not empty student.className}">
                                                                                    <span
                                                                                        class="badge badge-primary">${student.className}</span>
                                                                                </c:when>
                                                                                <c:otherwise>
                                                                                    <span class="text-muted">-</span>
                                                                                </c:otherwise>
                                                                            </c:choose>
                                                                        </td>
                                                                        <td>
                                                                            <c:choose>
                                                                                <c:when
                                                                                    test="${student.status == 'ACTIVE'}">
                                                                                    <span
                                                                                        class="badge badge-success">Hoạt
                                                                                        động</span>
                                                                                </c:when>
                                                                                <c:when
                                                                                    test="${student.status == 'BANNED'}">
                                                                                    <span class="badge badge-danger">Đã
                                                                                        khóa</span>
                                                                                </c:when>
                                                                                <c:otherwise>
                                                                                    <span
                                                                                        class="badge badge-neutral">Tạm
                                                                                        ẩn</span>
                                                                                </c:otherwise>
                                                                            </c:choose>
                                                                        </td>
                                                                        <td>
                                                                            <div class="flex items-center gap-1">
                                                                                <a href="${pageContext.request.contextPath}/admin/students?action=edit&id=${student.userId}"
                                                                                    class="btn btn-sm btn-ghost"
                                                                                    title="Sửa">
                                                                                    <i data-lucide="edit-2"></i>
                                                                                </a>
                                                                                <a href="${pageContext.request.contextPath}/admin/students?action=history&id=${student.userId}"
                                                                                    class="btn btn-sm btn-ghost text-primary"
                                                                                    title="Lịch sử thi">
                                                                                    <i data-lucide="history"></i>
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
                                                                                    data-id="${student.userId}"
                                                                                    data-name="${student.fullName}"
                                                                                    onclick="confirmDelete(this)"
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
                                        </div>
                                    </div>
                                </div>
                            </main>
                        </div>

                        <!-- Delete Confirmation Modal -->
                        <div id="deleteModal" class="modal">
                            <div class="modal-content">
                                <div class="modal-header">
                                    <h3 class="modal-title">Xác nhận xóa</h3>
                                    <button type="button" class="modal-close" onclick="closeModal()">&times;</button>
                                </div>
                                <div class="modal-body">
                                    <p>Bạn có chắc muốn xóa sinh viên <strong id="deleteName"></strong>?</p>
                                    <p class="text-muted text-sm mt-2">Hành động này không thể hoàn tác.</p>
                                </div>
                                <div class="modal-footer">
                                    <button type="button" class="btn btn-ghost" onclick="closeModal()">Hủy</button>
                                    <a id="deleteLink" href="#" class="btn btn-danger">Xóa</a>
                                </div>
                            </div>
                        </div>

                        <script>
                            lucide.createIcons();

                            function confirmDelete(btn) {
                                const id = btn.getAttribute('data-id');
                                const name = btn.getAttribute('data-name');
                                document.getElementById('deleteName').textContent = name;
                                document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/students?action=delete&id=' + id;
                                document.getElementById('deleteModal').classList.add('show');
                            }

                            function closeModal() {
                                document.getElementById('deleteModal').classList.remove('show');
                            }
                        </script>
                    </body>

                    </html>