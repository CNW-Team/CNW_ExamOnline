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
                            <title>Báo cáo - Admin</title>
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
                                        <a href="${pageContext.request.contextPath}/admin/exams" class="nav-item">
                                            <span class="nav-icon"><i data-lucide="file-text"></i></span> Quản lý đề thi
                                        </a>
                                        <a href="${pageContext.request.contextPath}/admin/classes" class="nav-item">
                                            <span class="nav-icon"><i data-lucide="users"></i></span> Quản lý lớp/SV
                                        </a>
                                        <a href="${pageContext.request.contextPath}/admin/results"
                                            class="nav-item active">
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
                                        <h1 class="page-title">Báo cáo kết quả thi</h1>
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
                                                <h2 class="text-xl font-semibold">Danh sách kết quả thi</h2>
                                                <p class="text-sm text-muted">Xem và quản lý kết quả thi của sinh viên
                                                </p>
                                            </div>
                                        </div>

                                        <!-- Filter -->
                                        <div class="filter-bar">
                                            <form action="${pageContext.request.contextPath}/admin/results" method="get"
                                                class="flex gap-3 flex-wrap items-center">
                                                <select name="examId" class="form-select" style="width: 250px;">
                                                    <option value="">Tất cả đề thi</option>
                                                    <c:forEach var="e" items="${exams}">
                                                        <option value="${e.examId}" ${param.examId==e.examId
                                                            ? 'selected' : '' }>${e.examCode} - ${e.title}</option>
                                                    </c:forEach>
                                                </select>
                                                <select name="classId" class="form-select" style="width: 180px;">
                                                    <option value="">Tất cả lớp</option>
                                                    <c:forEach var="c" items="${classes}">
                                                        <option value="${c.classId}" ${param.classId==c.classId
                                                            ? 'selected' : '' }>${c.className}</option>
                                                    </c:forEach>
                                                </select>
                                                <select name="status" class="form-select" style="width: 150px;">
                                                    <option value="">Tất cả trạng thái</option>
                                                    <option value="SUBMITTED" ${param.status=='SUBMITTED' ? 'selected'
                                                        : '' }>Đã nộp</option>
                                                    <option value="IN_PROGRESS" ${param.status=='IN_PROGRESS'
                                                        ? 'selected' : '' }>Đang làm</option>
                                                    <option value="EXPIRED" ${param.status=='EXPIRED' ? 'selected' : ''
                                                        }>Hết giờ</option>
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
                                                        <th>Sinh viên</th>
                                                        <th style="width: 100px;">Mã SV</th>
                                                        <th>Đề thi</th>
                                                        <th style="width: 80px;">Lớp</th>
                                                        <th style="width: 100px;">Điểm</th>
                                                        <th style="width: 80px;">Đúng</th>
                                                        <th style="width: 100px;">Thời gian</th>
                                                        <th style="width: 100px;">Trạng thái</th>
                                                        <th style="width: 150px;">Nộp lúc</th>
                                                        <th style="width: 80px;">Thao tác</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <c:choose>
                                                        <c:when test="${empty results}">
                                                            <tr>
                                                                <td colspan="11" class="text-center text-muted py-8">
                                                                    Chưa có kết quả thi nào</td>
                                                            </tr>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <c:forEach var="r" items="${results}" varStatus="loop">
                                                                <tr>
                                                                    <td class="text-muted">${loop.index + 1}</td>
                                                                    <td class="font-medium">${r.studentName}</td>
                                                                    <td><span
                                                                            class="font-mono text-sm">${r.studentCode}</span>
                                                                    </td>
                                                                    <td>
                                                                        <div class="font-medium">${r.examTitle}</div>
                                                                    </td>
                                                                    <td>${r.className}</td>
                                                                    <td>
                                                                        <span
                                                                            class="font-bold text-lg ${r.passed ? 'text-success' : 'text-danger'}">${r.score}</span>
                                                                    </td>
                                                                    <td class="text-center">
                                                                        ${r.correctAnswers}/${r.totalQuestions}</td>
                                                                    <td class="text-center">
                                                                        <c:if test="${r.timeSpent > 0}">
                                                                            ${r.timeSpent / 60}:${r.timeSpent % 60 < 10
                                                                                ? '0' : '' }${r.timeSpent % 60} </c:if>
                                                                    </td>
                                                                    <td>
                                                                        <c:choose>
                                                                            <c:when test="${r.status == 'SUBMITTED'}">
                                                                                <c:choose>
                                                                                    <c:when test="${r.passed}"><span
                                                                                            class="badge badge-success">Đạt</span>
                                                                                    </c:when>
                                                                                    <c:otherwise><span
                                                                                            class="badge badge-danger">Không
                                                                                            đạt</span></c:otherwise>
                                                                                </c:choose>
                                                                            </c:when>
                                                                            <c:when test="${r.status == 'IN_PROGRESS'}">
                                                                                <span class="badge badge-warning">Đang
                                                                                    làm</span></c:when>
                                                                            <c:otherwise><span
                                                                                    class="badge badge-neutral">Hết
                                                                                    giờ</span></c:otherwise>
                                                                        </c:choose>
                                                                    </td>
                                                                    <td class="text-sm">
                                                                        <c:if test="${not empty r.submitTime}">
                                                                            <fmt:formatDate value="${r.submitTime}"
                                                                                pattern="dd/MM/yyyy HH:mm" />
                                                                        </c:if>
                                                                    </td>
                                                                    <td>
                                                                        <button type="button"
                                                                            class="btn btn-sm btn-ghost text-danger"
                                                                            onclick="confirmDelete(${r.resultId})"
                                                                            title="Xóa">
                                                                            <i data-lucide="trash-2"></i>
                                                                        </button>
                                                                    </td>
                                                                </tr>
                                                            </c:forEach>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </tbody>
                                            </table>
                                        </div>
                                        <div class="mt-4 text-sm text-muted">Tổng cộng:
                                            <strong>${fn:length(results)}</strong> kết quả</div>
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
                                        <p>Bạn có chắc chắn muốn xóa kết quả thi này?</p>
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
                                    document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/results?action=delete&id=' + id;
                                    document.getElementById('deleteModal').classList.add('active');
                                }
                                function closeModal() {
                                    document.getElementById('deleteModal').classList.remove('active');
                                }
                            </script>
                        </body>

                        </html>