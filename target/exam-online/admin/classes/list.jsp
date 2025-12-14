<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fn" uri="jakarta.tags.functions"%>
<%@ page isELIgnored="false"%>
<% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath() + "/index.jsp"); return; } %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý lớp học - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>
<body class="bg-neutral-light">
    <div class="admin-layout">
        <jsp:include page="/admin/includes/sidebar.jsp" />

        <main class="main-content">
            <header class="top-header">
                <h1 class="page-title">Quản lý lớp học</h1>
                <div class="user-menu">
                    <div class="flex items-center gap-2">
                        <div class="user-avatar">${fn:substring(sessionScope.currentUser.fullName, 0, 1)}</div>
                        <span class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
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
                        <h2 class="text-xl font-semibold">Danh sách lớp học</h2>
                        <p class="text-sm text-muted">Quản lý lớp học và sinh viên trong lớp</p>
                    </div>
                    <div class="flex gap-2">
                        <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-outline-primary">
                            <i data-lucide="users"></i> Quản lý SV
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/classes?action=new" class="btn btn-primary">
                            <i data-lucide="plus"></i> Thêm lớp
                        </a>
                    </div>
                </div>

                <div class="filter-bar">
                    <form action="${pageContext.request.contextPath}/admin/classes" method="get" class="flex gap-3 items-center flex-wrap">
                        <div class="search-box flex-1 min-w-[250px]">
                            <span class="search-icon"><i data-lucide="search"></i></span>
                            <input type="text" name="keyword" value="${keyword}" class="form-input" placeholder="Tìm mã lớp, tên lớp, khoa...">
                        </div>
                        <button type="submit" class="btn btn-primary">
                            <i data-lucide="search"></i> Tìm kiếm
                        </button>
                    </form>
                </div>

                <!-- Classes Table -->
                <div class="card">
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th style="width: 120px;">Mã lớp</th>
                                        <th>Tên lớp</th>
                                        <th style="width: 160px;">Khoa</th>
                                        <th style="width: 80px;">Khóa</th>
                                        <th style="width: 100px;">Số SV</th>
                                        <th style="width: 100px;">Trạng thái</th>
                                        <th style="width: 150px;">Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:choose>
                                        <c:when test="${empty classes}">
                                            <tr>
                                                <td colspan="7" class="text-center py-8">
                                                    <div class="text-muted">
                                                        <i data-lucide="inbox" class="w-12 h-12 mx-auto mb-2 opacity-50"></i>
                                                        <p>Chưa có lớp học nào</p>
                                                    </div>
                                                </td>
                                            </tr>
                                        </c:when>
                                        <c:otherwise>
                                            <c:forEach var="cls" items="${classes}">
                                                <tr>
                                                    <td><span class="font-mono font-medium">${cls.classCode}</span></td>
                                                    <td class="font-medium">${cls.className}</td>
                                                    <td><span class="badge badge-primary">${cls.department}</span></td>
                                                    <td class="text-center">${cls.courseYear}</td>
                                                    <td class="text-center">
                                                        <span class="font-semibold text-primary">${cls.studentCount}</span> SV
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${cls.status == 'ACTIVE'}">
                                                                <span class="badge badge-success">Hoạt động</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge badge-neutral">Tạm ẩn</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <div class="flex items-center gap-1">
                                                            <a href="${pageContext.request.contextPath}/admin/classes?action=view&id=${cls.classId}" 
                                                               class="btn btn-sm btn-ghost text-primary" title="Xem chi tiết">
                                                                <i data-lucide="eye"></i>
                                                            </a>
                                                            <a href="${pageContext.request.contextPath}/admin/classes?action=edit&id=${cls.classId}" 
                                                               class="btn btn-sm btn-ghost" title="Sửa">
                                                                <i data-lucide="edit-2"></i>
                                                            </a>
                                                            <button type="button" class="btn btn-sm btn-ghost text-danger" 
                                                                    data-id="${cls.classId}" data-name="${cls.className}" 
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
                    </div>
                </div>
                <div class="mt-4 text-sm text-muted">
                    Tổng cộng: <strong>${fn:length(classes)}</strong> lớp học
                </div>
            </div>
        </main>
    </div>

    <!-- Delete Modal -->
    <div id="deleteModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3 class="modal-title">Xác nhận xóa</h3>
                <button type="button" class="modal-close" onclick="closeModal()">&times;</button>
            </div>
            <div class="modal-body">
                <p>Bạn có chắc chắn muốn xóa lớp "<strong id="deleteName"></strong>"?</p>
                <p class="text-muted text-sm mt-2">Tất cả sinh viên trong lớp sẽ bị gỡ khỏi lớp này.</p>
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
            document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/classes?action=delete&id=' + id;
            document.getElementById('deleteModal').classList.add('show');
        }

        function closeModal() {
            document.getElementById('deleteModal').classList.remove('show');
        }
    </script>
</body>
</html>