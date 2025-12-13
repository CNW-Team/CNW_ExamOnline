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
                        <title>Ngân hàng câu hỏi - Admin</title>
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
                                    <a href="${pageContext.request.contextPath}/admin/questions"
                                        class="nav-item active">
                                        <span class="nav-icon"><i data-lucide="database"></i></span> Ngân hàng câu hỏi
                                    </a>
                                    <a href="${pageContext.request.contextPath}/admin/exams" class="nav-item">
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
                                    <a href="${pageContext.request.contextPath}/logout" class="nav-item logout-item">
                                        <span class="nav-icon"><i data-lucide="log-out"></i></span> Đăng xuất
                                    </a>
                                </div>
                            </aside>

                            <main class="main-content">
                                <header class="top-header">
                                    <h1 class="page-title">Ngân hàng câu hỏi</h1>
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

                                    <div class="page-header">
                                        <div>
                                            <h2 class="text-xl font-semibold">Danh sách câu hỏi</h2>
                                            <p class="text-sm text-muted">Quản lý ngân hàng câu hỏi trắc nghiệm</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/admin/questions?action=new"
                                            class="btn btn-primary">
                                            <i data-lucide="plus"></i> Thêm câu hỏi
                                        </a>
                                    </div>

                                    <!-- Filter Bar -->
                                    <div class="filter-bar">
                                        <form action="${pageContext.request.contextPath}/admin/questions" method="get"
                                            class="flex gap-3 flex-wrap items-center w-full">
                                            <div class="search-box">
                                                <span class="search-icon"><i data-lucide="search"></i></span>
                                                <input type="text" name="keyword" value="${keyword}" class="form-input"
                                                    placeholder="Tìm nội dung, tags...">
                                            </div>
                                            <select name="subjectId" class="form-select" style="width: 180px;">
                                                <option value="">Tất cả môn</option>
                                                <c:forEach var="s" items="${subjects}">
                                                    <option value="${s.subjectId}" ${selectedSubjectId==s.subjectId
                                                        ? 'selected' : '' }>${s.subjectName}</option>
                                                </c:forEach>
                                            </select>
                                            <select name="level" class="form-select" style="width: 140px;">
                                                <option value="">Tất cả mức độ</option>
                                                <option value="EASY" ${selectedLevel=='EASY' ? 'selected' : '' }>Dễ
                                                </option>
                                                <option value="MEDIUM" ${selectedLevel=='MEDIUM' ? 'selected' : '' }>
                                                    Trung bình</option>
                                                <option value="HARD" ${selectedLevel=='HARD' ? 'selected' : '' }>Khó
                                                </option>
                                            </select>
                                            <button type="submit" class="btn btn-primary">Lọc</button>
                                        </form>
                                    </div>

                                    <!-- Table -->
                                    <div class="table-container">
                                        <table class="table">
                                            <thead>
                                                <tr>
                                                    <th style="width: 50px;">#</th>
                                                    <th>Nội dung câu hỏi</th>
                                                    <th style="width: 120px;">Môn học</th>
                                                    <th style="width: 100px;">Loại</th>
                                                    <th style="width: 100px;">Mức độ</th>
                                                    <th style="width: 80px;">Điểm</th>
                                                    <th style="width: 100px;">Trạng thái</th>
                                                    <th style="width: 120px;">Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${empty questions}">
                                                        <tr>
                                                            <td colspan="8" class="text-center text-muted py-8">Chưa có
                                                                câu hỏi nào</td>
                                                        </tr>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:forEach var="q" items="${questions}" varStatus="loop">
                                                            <tr>
                                                                <td class="text-muted">${loop.index + 1}</td>
                                                                <td>
                                                                    <div class="font-medium truncate"
                                                                        style="max-width: 400px;" title="${q.content}">
                                                                        ${fn:substring(q.content, 0,
                                                                        80)}${fn:length(q.content) > 80 ? '...' : ''}
                                                                    </div>
                                                                    <c:if test="${not empty q.tags}">
                                                                        <div class="text-xs text-muted mt-1">Tags:
                                                                            ${q.tags}</div>
                                                                    </c:if>
                                                                </td>
                                                                <td><span
                                                                        class="badge badge-primary">${q.subjectName}</span>
                                                                </td>
                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${q.questionType == 'SINGLE'}">Một
                                                                            đáp án</c:when>
                                                                        <c:when test="${q.questionType == 'MULTI'}">
                                                                            Nhiều đáp án</c:when>
                                                                        <c:otherwise>Điền từ</c:otherwise>
                                                                    </c:choose>
                                                                </td>
                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${q.level == 'EASY'}"><span
                                                                                class="badge badge-success">Dễ</span>
                                                                        </c:when>
                                                                        <c:when test="${q.level == 'MEDIUM'}"><span
                                                                                class="badge badge-warning">TB</span>
                                                                        </c:when>
                                                                        <c:otherwise><span
                                                                                class="badge badge-danger">Khó</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>
                                                                <td class="text-center">${q.points}</td>
                                                                <td>
                                                                    <c:choose>
                                                                        <c:when test="${q.status == 'ACTIVE'}"><span
                                                                                class="badge badge-success">Active</span>
                                                                        </c:when>
                                                                        <c:otherwise><span
                                                                                class="badge badge-neutral">Inactive</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </td>
                                                                <td>
                                                                    <div class="flex items-center gap-1">
                                                                        <a href="${pageContext.request.contextPath}/admin/questions?action=edit&id=${q.questionId}"
                                                                            class="btn btn-sm btn-ghost" title="Sửa">
                                                                            <i data-lucide="edit-2"></i>
                                                                        </a>
                                                                        <button type="button"
                                                                            class="btn btn-sm btn-ghost text-danger"
                                                                            onclick="confirmDelete(${q.questionId})"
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
                                        <strong>${fn:length(questions)}</strong> câu hỏi</div>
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
                                    <p>Bạn có chắc chắn muốn xóa câu hỏi này?</p>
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
                                document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/questions?action=delete&id=' + id;
                                document.getElementById('deleteModal').classList.add('active');
                            }
                            function closeModal() {
                                document.getElementById('deleteModal').classList.remove('active');
                            }
                        </script>
                    </body>

                    </html>