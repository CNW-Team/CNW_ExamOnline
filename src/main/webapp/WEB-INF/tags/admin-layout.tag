<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page isELIgnored="false" %>
<%
    // Kiểm tra đăng nhập và quyền admin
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
    <title>${param.pageTitle} - Admin | Hệ Thống Trắc Nghiệm</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <!-- Lucide Icons CDN -->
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
                <!-- Dashboard -->
                <a href="${pageContext.request.contextPath}/admin/dashboard" 
                   class="nav-item ${param.activeMenu == 'dashboard' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="layout-dashboard"></i></span>
                    Dashboard
                </a>
                
                <!-- Quản lý Đào tạo -->
                <div class="nav-section-title">Quản lý Đào tạo</div>
                
                <a href="${pageContext.request.contextPath}/admin/subjects" 
                   class="nav-item ${param.activeMenu == 'subjects' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="book-open"></i></span>
                    Môn học
                </a>
                
                <a href="${pageContext.request.contextPath}/admin/classes" 
                   class="nav-item ${param.activeMenu == 'classes' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="users"></i></span>
                    Lớp học
                </a>
                
                <a href="${pageContext.request.contextPath}/admin/students" 
                   class="nav-item ${param.activeMenu == 'students' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="user-check"></i></span>
                    Sinh viên
                </a>
                
                <!-- Ngân hàng câu hỏi -->
                <div class="nav-section-title">Ngân hàng Câu hỏi</div>
                
                <a href="${pageContext.request.contextPath}/admin/question-groups" 
                   class="nav-item ${param.activeMenu == 'question-groups' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="folder"></i></span>
                    Nhóm câu hỏi
                </a>
                
                <a href="${pageContext.request.contextPath}/admin/questions" 
                   class="nav-item ${param.activeMenu == 'questions' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="help-circle"></i></span>
                    Câu hỏi
                </a>
                
                <a href="${pageContext.request.contextPath}/admin/reports" 
                   class="nav-item ${param.activeMenu == 'reports' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="flag"></i></span>
                    Báo lỗi
                </a>
                
                <!-- Tổ chức Thi -->
                <div class="nav-section-title">Tổ chức Thi</div>
                
                <a href="${pageContext.request.contextPath}/admin/exams" 
                   class="nav-item ${param.activeMenu == 'exams' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="file-text"></i></span>
                    Đề thi
                </a>
                
                <a href="${pageContext.request.contextPath}/admin/results" 
                   class="nav-item ${param.activeMenu == 'results' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="bar-chart-2"></i></span>
                    Kết quả thi
                </a>
                
                <!-- Hệ thống -->
                <div class="nav-section-title">Hệ thống</div>
                
                <a href="${pageContext.request.contextPath}/admin/settings" 
                   class="nav-item ${param.activeMenu == 'settings' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="settings"></i></span>
                    Cài đặt
                </a>
                
                <a href="${pageContext.request.contextPath}/admin/logs" 
                   class="nav-item ${param.activeMenu == 'logs' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="activity"></i></span>
                    Nhật ký
                </a>
            </nav>
            
            <!-- Sidebar Footer -->
            <div class="p-4 border-t" style="border-color: rgba(255,255,255,0.1);">
                <a href="${pageContext.request.contextPath}/logout" class="nav-item text-danger">
                    <span class="nav-icon"><i data-lucide="log-out"></i></span>
                    Đăng xuất
                </a>
            </div>
        </aside>
        
        <!-- Main Content -->
        <main class="main-content">
            <!-- Top Header -->
            <header class="top-header">
                <div class="flex items-center gap-4">
                    <button class="btn btn-ghost lg:hidden" onclick="toggleSidebar()">
                        <i data-lucide="menu"></i>
                    </button>
                    <h1 class="page-title">${param.pageTitle}</h1>
                </div>
                
                <div class="user-menu">
                    <!-- Notifications -->
                    <button class="btn btn-ghost relative">
                        <i data-lucide="bell"></i>
                        <span class="absolute top-0 right-0 w-2 h-2 bg-danger rounded-full"></span>
                    </button>
                    
                    <!-- User Info -->
                    <div class="dropdown">
                        <button class="flex items-center gap-2 cursor-pointer" onclick="toggleDropdown(this)">
                            <div class="user-avatar">
                                ${fn:substring(sessionScope.currentUser.fullName, 0, 1)}
                            </div>
                            <div class="hidden md:block text-left">
                                <div class="text-sm font-medium">${sessionScope.currentUser.fullName}</div>
                                <div class="text-xs text-muted">Quản trị viên</div>
                            </div>
                            <i data-lucide="chevron-down" class="text-muted"></i>
                        </button>
                        <div class="dropdown-menu">
                            <a href="${pageContext.request.contextPath}/admin/profile" class="dropdown-item">
                                <i data-lucide="user"></i> Hồ sơ
                            </a>
                            <a href="${pageContext.request.contextPath}/admin/settings" class="dropdown-item">
                                <i data-lucide="settings"></i> Cài đặt
                            </a>
                            <div class="dropdown-divider"></div>
                            <a href="${pageContext.request.contextPath}/logout" class="dropdown-item text-danger">
                                <i data-lucide="log-out"></i> Đăng xuất
                            </a>
                        </div>
                    </div>
                </div>
            </header>
            
            <!-- Content Area -->
            <div class="content-area">
                <!-- Alert Messages -->
                <c:if test="${not empty successMessage}">
                    <div class="alert alert-success flex items-center gap-2">
                        <i data-lucide="check-circle"></i>
                        ${successMessage}
                    </div>
                </c:if>
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger flex items-center gap-2">
                        <i data-lucide="alert-circle"></i>
                        ${errorMessage}
                    </div>
                </c:if>
                
                <!-- Page Content will be inserted here -->
                <jsp:doBody />
            </div>
        </main>
    </div>
    
    <!-- Initialize Lucide Icons -->
    <script>
        lucide.createIcons();
        
        // Toggle Sidebar
        function toggleSidebar() {
            document.getElementById('sidebar').classList.toggle('open');
        }
        
        // Toggle Dropdown
        function toggleDropdown(btn) {
            const dropdown = btn.closest('.dropdown').querySelector('.dropdown-menu');
            dropdown.classList.toggle('show');
        }
        
        // Close dropdowns when clicking outside
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.dropdown')) {
                document.querySelectorAll('.dropdown-menu.show').forEach(function(menu) {
                    menu.classList.remove('show');
                });
            }
        });
    </script>
</body>
</html>
