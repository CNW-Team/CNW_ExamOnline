<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ page isELIgnored="false" %>
<%
    // Kiểm tra đăng nhập
    if (session.getAttribute("currentUser") == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    com.exam.model.User currentUser = (com.exam.model.User) session.getAttribute("currentUser");
    if (!"ADMIN".equals(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/home.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Admin | Hệ Thống Trắc Nghiệm</title>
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
                <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-item active">
                    <span class="nav-icon"><i data-lucide="layout-dashboard"></i></span>
                    Dashboard
                </a>

                <div class="nav-section-title">Quản lý Đào tạo</div>

                <a href="${pageContext.request.contextPath}/admin/subjects" class="nav-item">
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

                <a href="${pageContext.request.contextPath}/admin/results" class="nav-item">
                    <span class="nav-icon"><i data-lucide="bar-chart-2"></i></span>
                    Kết quả thi
                </a>
            </nav>

            <div class="p-4 border-t" style="border-color: rgba(255,255,255,0.1);">
                <a href="${pageContext.request.contextPath}/logout" class="nav-item" style="color: #ff6b6b;">
                    <span class="nav-icon"><i data-lucide="log-out"></i></span>
                    Đăng xuất
                </a>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <!-- Top Header -->
            <header class="top-header">
                <h1 class="page-title">Dashboard</h1>
                <div class="user-menu">
                    <div class="flex items-center gap-2">
                        <div class="user-avatar">
                            <c:out value="${fn:substring(sessionScope.currentUser.fullName, 0, 1)}" />
                        </div>
                        <div class="text-left">
                            <div class="text-sm font-medium">${sessionScope.currentUser.fullName}</div>
                            <div class="text-xs text-muted">Quản trị viên</div>
                        </div>
                    </div>
                </div>
            </header>

            <!-- Content Area -->
            <div class="content-area">
                <!-- Welcome Banner -->
                <div class="card mb-6" style="background: linear-gradient(135deg, var(--color-primary) 0%, var(--color-secondary) 100%);">
                    <div class="card-body text-white">
                        <h2 class="text-2xl font-bold mb-2">Xin chào, ${sessionScope.currentUser.fullName}! 👋</h2>
                        <p class="opacity-75">Chào mừng bạn quay lại hệ thống quản lý thi trắc nghiệm online.</p>
                    </div>
                </div>

                <!-- Stats Grid -->
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-6">
                    <!-- Môn học -->
                    <div class="stat-card">
                        <div class="flex items-center justify-between mb-4">
                            <div class="stat-icon bg-secondary-light text-primary">
                                <i data-lucide="book-open"></i>
                            </div>
                            <span class="badge badge-success">Hoạt động</span>
                        </div>
                        <div class="stat-value text-primary">${stats.totalSubjects != null ? stats.totalSubjects : 0}</div>
                        <div class="stat-label">Môn học</div>
                    </div>

                    <!-- Câu hỏi -->
                    <div class="stat-card">
                        <div class="flex items-center justify-between mb-4">
                            <div class="stat-icon" style="background-color: #fff3cd; color: #856404;">
                                <i data-lucide="help-circle"></i>
                            </div>
                            <span class="badge badge-warning">Ngân hàng</span>
                        </div>
                        <div class="stat-value" style="color: #856404;">${stats.totalQuestions != null ? stats.totalQuestions : 0}</div>
                        <div class="stat-label">Câu hỏi</div>
                    </div>

                    <!-- Đề thi -->
                    <div class="stat-card">
                        <div class="flex items-center justify-between mb-4">
                            <div class="stat-icon" style="background-color: #d4edda; color: #155724;">
                                <i data-lucide="file-text"></i>
                            </div>
                            <span class="badge badge-primary">${stats.activeExams != null ? stats.activeExams : 0} đang mở</span>
                        </div>
                        <div class="stat-value text-success">${stats.totalExams != null ? stats.totalExams : 0}</div>
                        <div class="stat-label">Đề thi</div>
                    </div>

                    <!-- Sinh viên -->
                    <div class="stat-card">
                        <div class="flex items-center justify-between mb-4">
                            <div class="stat-icon" style="background-color: #cce5ff; color: #004085;">
                                <i data-lucide="users"></i>
                            </div>
                            <span class="badge badge-success">${stats.activeStudents != null ? stats.activeStudents : 0} active</span>
                        </div>
                        <div class="stat-value" style="color: #004085;">${stats.totalStudents != null ? stats.totalStudents : 0}</div>
                        <div class="stat-label">Sinh viên</div>
                    </div>
                </div>

                <!-- Second Row Stats -->
                <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
                    <!-- Lớp học -->
                    <div class="card">
                        <div class="card-body flex items-center gap-4">
                            <div class="stat-icon bg-neutral-200 text-neutral" style="width: 3.5rem; height: 3.5rem;">
                                <i data-lucide="graduation-cap"></i>
                            </div>
                            <div>
                                <div class="text-2xl font-bold text-main">${stats.totalClasses != null ? stats.totalClasses : 0}</div>
                                <div class="text-sm text-muted">Lớp học</div>
                            </div>
                        </div>
                    </div>

                    <!-- Bài nộp -->
                    <div class="card">
                        <div class="card-body flex items-center gap-4">
                            <div class="stat-icon" style="background-color: #d4edda; color: #155724; width: 3.5rem; height: 3.5rem;">
                                <i data-lucide="check-circle"></i>
                            </div>
                            <div>
                                <div class="text-2xl font-bold text-success">${stats.totalSubmissions != null ? stats.totalSubmissions : 0}</div>
                                <div class="text-sm text-muted">Bài đã nộp</div>
                            </div>
                        </div>
                    </div>

                    <!-- Báo lỗi -->
                    <div class="card">
                        <div class="card-body flex items-center gap-4">
                            <div class="stat-icon" style="background-color: #f8d7da; color: #721c24; width: 3.5rem; height: 3.5rem;">
                                <i data-lucide="flag"></i>
                            </div>
                            <div>
                                <div class="text-2xl font-bold text-danger">${stats.pendingReports != null ? stats.pendingReports : 0}</div>
                                <div class="text-sm text-muted">Báo lỗi chờ xử lý</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Quick Actions -->
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title flex items-center gap-2">
                            <i data-lucide="zap" style="color: var(--color-warning);"></i>
                            Thao tác nhanh
                        </h3>
                    </div>
                    <div class="card-body">
                        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
                            <a href="${pageContext.request.contextPath}/admin/subjects?action=new" class="btn btn-outline-primary w-full">
                                <i data-lucide="plus"></i> Thêm môn học
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/questions?action=new" class="btn btn-outline-primary w-full">
                                <i data-lucide="plus"></i> Thêm câu hỏi
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/exams?action=new" class="btn btn-outline-primary w-full">
                                <i data-lucide="plus"></i> Tạo đề thi
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/students?action=new" class="btn btn-outline-primary w-full">
                                <i data-lucide="plus"></i> Thêm sinh viên
                            </a>
                        </div>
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