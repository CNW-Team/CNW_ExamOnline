<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
            <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
                <%@ page isELIgnored="false" %>
                    <% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath()
                        + "/index.jsp" ); return; } %>
                        <!DOCTYPE html>
                        <html lang="vi">

                        <head>
                            <meta charset="UTF-8">
                            <meta name="viewport" content="width=device-width, initial-scale=1.0">
                            <title>Quản lý đề thi - Admin</title>
                            <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                            <script src="https://unpkg.com/lucide@latest"></script>
                        </head>

                        <body class="bg-neutral-light">
                            <div class="admin-layout">
                                <!-- Sidebar -->
                                <aside class="sidebar">
                                    <div class="sidebar-header">
                                        <a href="${pageContext.request.contextPath}/admin/dashboard"
                                            class="sidebar-logo">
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
                                            <span class="nav-icon"><i data-lucide="database"></i></span> Ngân hàng câu
                                            hỏi
                                        </a>
                                        <a href="${pageContext.request.contextPath}/admin/exams"
                                            class="nav-item active">
                                            <span class="nav-icon"><i data-lucide="file-text"></i></span> Quản lý đề thi
                                        </a>
                                        <a href="${pageContext.request.contextPath}/admin/classes" class="nav-item">
                                            <span class="nav-icon"><i data-lucide="users"></i></span> Quản lý lớp/SV
                                        </a>
                                        <a href="${pageContext.request.contextPath}/admin/results" class="nav-item">
                                            <span class="nav-icon"><i data-lucide="bar-chart-3"></i></span> Báo cáo
                                        </a>
                                    </nav>
                                    <div class="sidebar-footer">
                                        <a href="${pageContext.request.contextPath}/logout"
                                            class="nav-item logout-item">
                                            <span class="nav-icon"><i data-lucide="log-out"></i></span> Đăng xuất
                                        </a>
                                    </div>
                                </aside>

                                <main class="main-content">
                                    <header class="top-header">
                                        <h1 class="page-title">Quản lý đề thi</h1>
                                        <div class="user-menu">
                                            <div class="flex items-center gap-2">
                                                <div class="user-avatar">
                                                    ${fn:substring(sessionScope.currentUser.fullName, 0, 1)}</div>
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

                                        <div class="page-header">
                                            <div>
                                                <h2 class="text-xl font-semibold">Danh sách đề thi</h2>
                                                <p class="text-sm text-muted">Quản lý và công bố đề thi trắc nghiệm</p>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/admin/exams?action=new"
                                                class="btn btn-primary">
                                                <i data-lucide="plus"></i> Tạo đề thi
                                            </a>
                                        </div>

                                        <!-- Filter -->
                                        <div class="filter-bar">
                                            <form action="${pageContext.request.contextPath}/admin/exams" method="get"
                                                class="flex gap-3 flex-wrap items-center">
                                                <div class="search-box">
                                                    <span class="search-icon"><i data-lucide="search"></i></span>
                                                    <input type="text" name="keyword" value="${param.keyword}"
                                                        class="form-input" placeholder="Tìm tiêu đề, mã đề...">
                                                </div>
                                                <select name="subjectId" class="form-select" style="width: 180px;">
                                                    <option value="">Tất cả môn</option>
                                                    <c:forEach var="s" items="${subjects}">
                                                        <option value="${s.subjectId}" ${param.subjectId==s.subjectId
                                                            ? 'selected' : '' }>${s.subjectName}</option>
                                                    </c:forEach>
                                                </select>
                                                <select name="status" class="form-select" style="width: 150px;">
                                                    <option value="">Tất cả trạng thái</option>
                                                    <option value="DRAFT" ${param.status=='DRAFT' ? 'selected' : '' }>
                                                        Nháp</option>
                                                    <option value="PUBLISHED" ${param.status=='PUBLISHED' ? 'selected'
                                                        : '' }>Đã công bố</option>
                                                    <option value="CLOSED" ${param.status=='CLOSED' ? 'selected' : '' }>
                                                        Đã đóng</option>
                                                </select>
                                                <button type="submit" class="btn btn-primary">Lọc</button>
                                            </form>
                                        </div>

                                        <!-- Table -->
                                        <div class="table-container">
                                            <table class="table">
                                                <thead>
                                                    <tr>
                                                        <th style="width: 100px;">Mã đề</th>
                                                        <th>Tiêu đề</th>
                                                        <th style="width: 120px;">Môn học</th>
                                                        <th style="width: 80px;">Số câu</th>
                                                        <th style="width: 80px;">Thời gian</th>
                                                        <th style="width: 150px;">Thời gian thi</th>
                                                        <th style="width: 100px;">Trạng thái</th>
                                                        <th style="width: 80px;">Lượt thi</th>
                                                        <th style="width: 130px;">Thao tác</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <c:choose>
                                                        <c:when test="${empty exams}">
                                                            <tr>
                                                                <td colspan="9" class="text-center text-muted py-8">Chưa
                                                                    có đề thi nào</td>
                                                            </tr>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <c:forEach var="e" items="${exams}">
                                                                <tr>
                                                                    <td><span
                                                                            class="font-mono text-sm">${e.examCode}</span>
                                                                    </td>
                                                                    <td>
                                                                        <div class="font-medium">${e.title}</div>
                                                                        <c:if test="${not empty e.description}">
                                                                            <div class="text-xs text-muted">
                                                                                ${fn:substring(e.description, 0, 50)}...
                                                                            </div>
                                                                        </c:if>
                                                                    </td>
                                                                    <td><span
                                                                            class="badge badge-primary">${e.subjectName}</span>
                                                                    </td>
                                                                    <td class="text-center">${e.totalQuestions}</td>
                                                                    <td class="text-center">${e.duration} phút</td>
                                                                    <td class="text-sm">
                                                                        <div>
                                                                            <fmt:formatDate value="${e.startTime}"
                                                                                pattern="dd/MM/yyyy HH:mm" />
                                                                        </div>
                                                                        <div class="text-muted">đến
                                                                            <fmt:formatDate value="${e.endTime}"
                                                                                pattern="dd/MM/yyyy HH:mm" />
                                                                        </div>
                                                                    </td>
                                                                    <td>
                                                                        <c:choose>
                                                                            <c:when test="${e.status == 'DRAFT'}"><span
                                                                                    class="badge badge-neutral">Nháp</span>
                                                                            </c:when>
                                                                            <c:when test="${e.status == 'PUBLISHED'}">
                                                                                <span class="badge badge-success">Đang
                                                                                    mở</span></c:when>
                                                                            <c:otherwise><span
                                                                                    class="badge badge-danger">Đã
                                                                                    đóng</span></c:otherwise>
                                                                        </c:choose>
                                                                    </td>
                                                                    <td class="text-center">${e.attemptCount}</td>
                                                                    <td>
                                                                        <div class="flex items-center gap-1">
                                                                            <a href="${pageContext.request.contextPath}/admin/exams?action=edit&id=${e.examId}"
                                                                                class="btn btn-sm btn-ghost"
                                                                                title="Sửa">
                                                                                <i data-lucide="edit-2"></i>
                                                                            </a>
                                                                            <c:if test="${e.status == 'DRAFT'}">
                                                                                <a href="${pageContext.request.contextPath}/admin/exams?action=publish&id=${e.examId}"
                                                                                    class="btn btn-sm btn-ghost text-success"
                                                                                    title="Công bố">
                                                                                    <i data-lucide="send"></i>
                                                                                </a>
                                                                            </c:if>
                                                                            <c:if test="${e.status == 'PUBLISHED'}">
                                                                                <a href="${pageContext.request.contextPath}/admin/exams?action=close&id=${e.examId}"
                                                                                    class="btn btn-sm btn-ghost text-warning"
                                                                                    title="Đóng">
                                                                                    <i data-lucide="lock"></i>
                                                                                </a>
                                                                            </c:if>
                                                                            <button type="button"
                                                                                class="btn btn-sm btn-ghost text-danger"
                                                                                onclick="confirmDelete(${e.examId})"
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
                                            <strong>${fn:length(exams)}</strong> đề thi</div>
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
                                        <p>Bạn có chắc chắn muốn xóa đề thi này?</p>
                                    </div>
                                    <div class="modal-footer">
                                        <button class="btn btn-ghost" onclick="closeModal()">Hủy</button>
                                        <a href="#" id="deleteLink" class="btn btn-danger">Xóa</a>
                                    </div>
                                </div>
                            </div>

                            <script>
                                lucide.createIcons();
                                function confirmDelete(id) {
                                    document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/exams?action=delete&id=' + id;
                                    document.getElementById('deleteModal').classList.add('active');
                                }
                                function closeModal() {
                                    document.getElementById('deleteModal').classList.remove('active');
                                }
                            </script>
                        </body>

                        </html>