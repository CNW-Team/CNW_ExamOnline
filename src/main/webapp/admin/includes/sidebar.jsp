<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
        <aside class="sidebar" id="sidebar">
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
                    class="nav-item ${pageContext.request.requestURI.contains('/dashboard') ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="layout-grid"></i></span>
                    Dashboard
                </a>

                <a href="${pageContext.request.contextPath}/admin/subjects"
                    class="nav-item ${pageContext.request.requestURI.contains('/subjects') ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="book-open"></i></span>
                    Quản lý môn học
                </a>

                <a href="${pageContext.request.contextPath}/admin/questions"
                    class="nav-item ${fn:contains(pageContext.request.requestURI, '/admin/questions') && !fn:contains(pageContext.request.requestURI, 'group') ? 'active' : ''}">
                    <i data-lucide="help-circle"></i> Ngân hàng câu hỏi
                </a>
                <a href="${pageContext.request.contextPath}/admin/exams"
                    class="nav-item ${fn:contains(pageContext.request.requestURI, '/admin/exams') ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="file-text"></i></span>
                    Quản lý đề thi
                </a>

                <a href="${pageContext.request.contextPath}/admin/classes"
                    class="nav-item ${pageContext.request.requestURI.contains('/classes') || pageContext.request.requestURI.contains('/students') ? 'active' : ''}">
                    <span class="nav-icon"><i data-lucide="users"></i></span>
                    Quản lý lớp/SV
                </a>
            </nav>

            <div class="sidebar-footer">
                <a href="${pageContext.request.contextPath}/logout" class="nav-item logout-item">
                    <span class="nav-icon"><i data-lucide="log-out"></i></span>
                    Đăng xuất
                </a>
            </div>
        </aside>