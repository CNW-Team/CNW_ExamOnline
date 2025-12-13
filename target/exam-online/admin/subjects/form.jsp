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
                        <title>${isEdit ? 'Sửa' : 'Thêm'} Môn học - Admin</title>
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

                                    <a href="${pageContext.request.contextPath}/admin/subjects" class="nav-item active">
                                        <span class="nav-icon"><i data-lucide="book-open"></i></span>
                                        Môn học
                                    </a>

                                    <a href="${pageContext.request.contextPath}/admin/classes" class="nav-item">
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
                                    <div class="flex items-center gap-4">
                                        <a href="${pageContext.request.contextPath}/admin/subjects"
                                            class="btn btn-ghost">
                                            <i data-lucide="arrow-left"></i>
                                        </a>
                                        <h1 class="page-title">${isEdit ? 'Sửa' : 'Thêm'} Môn học</h1>
                                    </div>
                                </header>

                                <div class="content-area">
                                    <!-- Error Message -->
                                    <c:if test="${not empty errorMessage}">
                                        <div class="alert alert-danger flex items-center gap-2 mb-4">
                                            <i data-lucide="alert-circle"></i>
                                            ${errorMessage}
                                        </div>
                                    </c:if>

                                    <!-- Form Card -->
                                    <div class="card max-w-2xl">
                                        <div class="card-header">
                                            <h3 class="card-title flex items-center gap-2">
                                                <i data-lucide="book-open"></i>
                                                Thông tin môn học
                                            </h3>
                                        </div>
                                        <div class="card-body">
                                            <form action="${pageContext.request.contextPath}/admin/subjects"
                                                method="post">
                                                <input type="hidden" name="action"
                                                    value="${isEdit ? 'update' : 'create'}">
                                                <c:if test="${isEdit}">
                                                    <input type="hidden" name="subjectId" value="${subject.subjectId}">
                                                </c:if>

                                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                                    <!-- Mã môn học -->
                                                    <div class="form-group">
                                                        <label class="form-label">
                                                            Mã môn học <span class="text-danger">*</span>
                                                        </label>
                                                        <input type="text" name="subjectCode"
                                                            value="${subject.subjectCode}" class="form-input"
                                                            placeholder="VD: TOEIC, GRAMMAR" required
                                                            pattern="[A-Za-z0-9_]+"
                                                            title="Chỉ chứa chữ cái, số và dấu gạch dưới"
                                                            style="text-transform: uppercase;">
                                                        <small class="text-muted">Mã duy nhất, không chứa khoảng
                                                            trắng</small>
                                                    </div>

                                                    <!-- Tên môn học -->
                                                    <div class="form-group">
                                                        <label class="form-label">
                                                            Tên môn học <span class="text-danger">*</span>
                                                        </label>
                                                        <input type="text" name="subjectName"
                                                            value="${subject.subjectName}" class="form-input"
                                                            placeholder="VD: Tiếng Anh TOEIC" required>
                                                    </div>
                                                </div>

                                                <!-- Mô tả -->
                                                <div class="form-group">
                                                    <label class="form-label">Mô tả</label>
                                                    <textarea name="description" class="form-input" rows="3"
                                                        placeholder="Mô tả ngắn về môn học...">${subject.description}</textarea>
                                                </div>

                                                <!-- Trạng thái -->
                                                <div class="form-group">
                                                    <label class="form-label">Trạng thái</label>
                                                    <div class="flex items-center gap-6">
                                                        <label class="flex items-center gap-2 cursor-pointer">
                                                            <input type="radio" name="status" value="ACTIVE"
                                                                class="form-radio" ${subject.status=='ACTIVE' || empty
                                                                subject.status ? 'checked' : '' }>
                                                            <span class="badge badge-success">Hoạt động</span>
                                                        </label>
                                                        <label class="flex items-center gap-2 cursor-pointer">
                                                            <input type="radio" name="status" value="INACTIVE"
                                                                class="form-radio" ${subject.status=='INACTIVE'
                                                                ? 'checked' : '' }>
                                                            <span class="badge badge-neutral">Tạm ẩn</span>
                                                        </label>
                                                    </div>
                                                </div>

                                                <!-- Actions -->
                                                <div class="flex items-center gap-3 mt-6 pt-4 border-t">
                                                    <button type="submit" class="btn btn-primary">
                                                        <i data-lucide="save"></i>
                                                        ${isEdit ? 'Cập nhật' : 'Thêm mới'}
                                                    </button>
                                                    <a href="${pageContext.request.contextPath}/admin/subjects"
                                                        class="btn btn-ghost">
                                                        Hủy bỏ
                                                    </a>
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