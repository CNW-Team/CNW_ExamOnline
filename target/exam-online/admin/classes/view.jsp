<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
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
    <title>Chi tiết lớp ${classObj.className} - Admin</title>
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
                    <a href="${pageContext.request.contextPath}/admin/classes" class="btn btn-ghost"><i data-lucide="arrow-left"></i></a>
                    <h1 class="page-title">Chi tiết lớp học</h1>
                </div>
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
                    <c:remove var="successMessage" scope="session"/>
                </c:if>
                
                <!-- Class Info Card -->
                <div class="card mb-6">
                    <div class="card-header flex items-center justify-between">
                        <h3 class="card-title flex items-center gap-2">
                            <i data-lucide="info"></i> Thông tin lớp học
                        </h3>
                        <a href="${pageContext.request.contextPath}/admin/classes?action=edit&id=${classObj.classId}" class="btn btn-sm btn-outline-primary">
                            <i data-lucide="edit-2"></i> Chỉnh sửa
                        </a>
                    </div>
                    <div class="card-body">
                        <div class="grid grid-cols-2 md:grid-cols-4 gap-6">
                            <div>
                                <div class="text-sm text-muted mb-1">Mã lớp</div>
                                <div class="font-bold text-lg">${classObj.classCode}</div>
                            </div>
                            <div>
                                <div class="text-sm text-muted mb-1">Tên lớp</div>
                                <div class="font-semibold">${classObj.className}</div>
                            </div>
                            <div>
                                <div class="text-sm text-muted mb-1">Khoa</div>
                                <span class="badge badge-primary">${classObj.department}</span>
                            </div>
                            <div>
                                <div class="text-sm text-muted mb-1">Khóa</div>
                                <div class="font-semibold">${classObj.courseYear}</div>
                            </div>
                        </div>
                        <div class="grid grid-cols-2 md:grid-cols-4 gap-6 mt-4">
                            <div>
                                <div class="text-sm text-muted mb-1">Trạng thái</div>
                                <c:choose>
                                    <c:when test="${classObj.status == 'ACTIVE'}">
                                        <span class="badge badge-success">Hoạt động</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge badge-neutral">Tạm ẩn</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div>
                                <div class="text-sm text-muted mb-1">Số sinh viên</div>
                                <div class="font-bold text-2xl text-primary">${fn:length(students)}</div>
                            </div>
                            <div>
                                <div class="text-sm text-muted mb-1">Ngày tạo</div>
                                <div class="text-sm"><fmt:formatDate value="${classObj.createdAt}" pattern="dd/MM/yyyy HH:mm"/></div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- Students List -->
                <div class="card">
                    <div class="card-header flex items-center justify-between">
                        <h3 class="card-title flex items-center gap-2">
                            <i data-lucide="user-check"></i> Danh sách sinh viên (${fn:length(students)})
                        </h3>
                        <a href="${pageContext.request.contextPath}/admin/students?action=new&classId=${classObj.classId}" class="btn btn-sm btn-primary">
                            <i data-lucide="plus"></i> Thêm sinh viên
                        </a>
                    </div>
                    <div class="card-body p-0">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th style="width: 50px;">#</th>
                                    <th style="width: 120px;">Mã SV</th>
                                    <th>Họ tên</th>
                                    <th style="width: 200px;">Email</th>
                                    <th style="width: 120px;">Số điện thoại</th>
                                    <th style="width: 100px;">Trạng thái</th>
                                    <th style="width: 120px;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty students}">
                                        <tr><td colspan="7" class="text-center text-muted py-8">Lớp này chưa có sinh viên</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="student" items="${students}" varStatus="loop">
                                            <tr>
                                                <td class="text-muted">${loop.index + 1}</td>
                                                <td><span class="font-mono font-medium">${student.studentCode}</span></td>
                                                <td class="font-medium">${student.fullName}</td>
                                                <td class="text-sm">${student.email}</td>
                                                <td>${student.phone}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${student.status == 'ACTIVE'}">
                                                            <span class="badge badge-success">Hoạt động</span>
                                                        </c:when>
                                                        <c:when test="${student.status == 'BANNED'}">
                                                            <span class="badge badge-danger">Đã khóa</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge badge-neutral">Tạm ẩn</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <div class="flex items-center gap-1">
                                                        <a href="${pageContext.request.contextPath}/admin/students?action=edit&id=${student.userId}" class="btn btn-sm btn-ghost" title="Sửa">
                                                            <i data-lucide="edit-2"></i>
                                                        </a>
                                                        <c:choose>
                                                            <c:when test="${student.status == 'BANNED'}">
                                                                <a href="${pageContext.request.contextPath}/admin/students?action=unban&id=${student.userId}&classId=${classObj.classId}" class="btn btn-sm btn-ghost text-success" title="Mở khóa">
                                                                    <i data-lucide="unlock"></i>
                                                                </a>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <a href="${pageContext.request.contextPath}/admin/students?action=ban&id=${student.userId}&classId=${classObj.classId}" class="btn btn-sm btn-ghost text-warning" title="Khóa">
                                                                    <i data-lucide="lock"></i>
                                                                </a>
                                                            </c:otherwise>
                                                        </c:choose>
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
        </main>
    </div>
    
    <script>lucide.createIcons();</script>
</body>
</html>
