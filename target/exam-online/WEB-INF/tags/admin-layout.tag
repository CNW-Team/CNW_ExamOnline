<%@ tag language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ attribute name="pageTitle" required="true" %>
<%@ attribute name="activeMenu" required="true" %>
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
    <title>${pageTitle} - Admin Portal</title>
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
                <a href="${pageContext.request.contextPath}/admin/dashboard" 
                   class="nav-item ${activeMenu == 'dashboard' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="layout-grid"></i></span>
                    Dashboard
                </a>

                <a href="${pageContext.request.contextPath}/admin/questions" 
                   class="nav-item ${activeMenu == 'questions' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="database"></i></span>
                    Ngân hàng câu hỏi
                </a>

                <a href="${pageContext.request.contextPath}/admin/exams" 
                   class="nav-item ${activeMenu == 'exams' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="file-text"></i></span>
                    Quản lý đề thi
                </a>

                <a href="${pageContext.request.contextPath}/admin/classes" 
                   class="nav-item ${activeMenu == 'classes' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="users"></i></span>
                    Quản lý lớp/SV
                </a>

                <a href="${pageContext.request.contextPath}/admin/results" 
                   class="nav-item ${activeMenu == 'results' ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="bar-chart-3"></i></span>
                    Báo cáo
                </a>
            </nav>

            <div class="sidebar-footer">
                <a href="${pageContext.request.contextPath}/logout" class="nav-item logout-item">
                    <span class="nav-icon"><i data-lucide="log-out"></i></span>
                    Đăng xuất
                </a>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="top-header">
                <h1 class="page-title">${pageTitle}</h1>
                <div class="user-menu">
                    <div class="flex items-center gap-2">
                        <div class="user-avatar">${fn:substring(sessionScope.currentUser.fullName, 0, 1)}</div>
                        <span class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
                    </div>
                </div>
            </header>

            <div class="content-area">
                <jsp:doBody/>
            </div>
        </main>
    </div>

    <script>lucide.createIcons();</script>
</body>
</html>
