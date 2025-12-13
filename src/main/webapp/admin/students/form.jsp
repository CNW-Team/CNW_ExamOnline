<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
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
    <title>${isEdit ? 'Sửa' : 'Thêm'} Sinh viên - Admin</title>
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
                <div class="flex items-center gap-4">
                    <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-ghost">
                        <i data-lucide="arrow-left"></i>
                    </a>
                    <h1 class="page-title">${isEdit ? 'Sửa' : 'Thêm'} Sinh viên</h1>
                </div>
            </header>

            <div class="content-area">
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger flex items-center gap-2 mb-4">
                        <i data-lucide="alert-circle"></i> ${errorMessage}
                    </div>
                </c:if>

                <div class="card max-w-2xl">
                    <div class="card-header">
                        <h3 class="card-title flex items-center gap-2">
                            <i data-lucide="user"></i> Thông tin sinh viên
                        </h3>
                    </div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/admin/students" method="post">
                            <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
                            <c:if test="${isEdit}">
                                <input type="hidden" name="userId" value="${student.userId}">
                            </c:if>

                            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                <div class="form-group">
                                    <label class="form-label">Mã sinh viên <span class="text-danger">*</span></label>
                                    <input type="text" name="studentCode" value="${student.studentCode}" class="form-input"
                                        placeholder="VD: 2021..." required style="text-transform: uppercase;">
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Họ và tên <span class="text-danger">*</span></label>
                                    <input type="text" name="fullName" value="${student.fullName}" class="form-input"
                                        placeholder="Nguyễn Văn A" required>
                                </div>
                            </div>

                            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                <div class="form-group">
                                    <label class="form-label">Email <span class="text-danger">*</span></label>
                                    <input type="email" name="email" value="${student.email}" class="form-input"
                                        placeholder="email@example.com" required>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">Số điện thoại</label>
                                    <input type="tel" name="phone" value="${student.phone}" class="form-input" placeholder="0123456789">
                                </div>
                            </div>

                            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                <div class="form-group">
                                    <label class="form-label">Lớp <span class="text-danger">*</span></label>
                                    <select name="classId" class="form-select" required>
                                        <option value="">-- Chọn lớp --</option>
                                        <c:forEach var="c" items="${classes}">
                                            <option value="${c.classId}" ${student.classId == c.classId ? 'selected' : ''}>${c.className}</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <c:if test="${!isEdit}">
                                    <div class="form-group">
                                        <label class="form-label">Mật khẩu <span class="text-danger">*</span></label>
                                        <input type="password" name="password" class="form-input" placeholder="Mật khẩu đăng nhập" required>
                                        <small class="text-muted">Tối thiểu 6 ký tự</small>
                                    </div>
                                </c:if>
                            </div>

                            <div class="form-group">
                                <label class="form-label">Trạng thái</label>
                                <div class="flex items-center gap-6">
                                    <label class="flex items-center gap-2 cursor-pointer">
                                        <input type="radio" name="status" value="ACTIVE" class="form-radio" 
                                            ${student.status == 'ACTIVE' || empty student.status ? 'checked' : ''}>
                                        <span class="badge badge-success">Hoạt động</span>
                                    </label>
                                    <label class="flex items-center gap-2 cursor-pointer">
                                        <input type="radio" name="status" value="INACTIVE" class="form-radio"
                                            ${student.status == 'INACTIVE' ? 'checked' : ''}>
                                        <span class="badge badge-neutral">Tạm ẩn</span>
                                    </label>
                                </div>
                            </div>

                            <div class="flex items-center gap-3 mt-6 pt-4 border-t">
                                <button type="submit" class="btn btn-primary">
                                    <i data-lucide="save"></i> ${isEdit ? 'Cập nhật' : 'Thêm mới'}
                                </button>
                                <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-ghost">Hủy bỏ</a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <script>lucide.createIcons();</script>
</body>
</html>