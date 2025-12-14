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
    <title>Chọn Môn Học - Ngân hàng câu hỏi</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>
<body class="bg-neutral-light">
    <div class="admin-layout">
        <!-- Sidebar giữ nguyên như cũ -->
        <!-- Sidebar -->
        <jsp:include page="/admin/includes/sidebar.jsp" />

        <main class="main-content">
            <header class="top-header">
                <h1 class="page-title">Ngân hàng câu hỏi</h1>
                <div class="user-menu">
                    <div class="flex items-center gap-2">
                        <div class="user-avatar">${fn:substring(sessionScope.currentUser.fullName, 0, 1)}</div>
                        <span class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
                    </div>
                </div>
            </header>

            <div class="content-area">
                <div class="page-header flex justify-between items-center">
                    <div>
                        <h2 class="text-xl font-semibold">Chọn Môn Học</h2>
                        <p class="text-sm text-muted">Chọn một môn học để xem và quản lý danh sách câu hỏi</p>
                    </div>
                    <!-- Nút thêm nhanh câu hỏi -->
                    <a href="${pageContext.request.contextPath}/admin/questions?action=new" class="btn btn-primary">
                        <i data-lucide="plus"></i> Thêm câu hỏi mới
                    </a>
                </div>

                <!-- Subjects Grid (Danh sách các thẻ môn học) -->
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6 mt-6">
                    <c:forEach var="s" items="${subjects}">
                        <!-- Link bấm vào để xem danh sách câu hỏi của môn học -->
                        <a href="${pageContext.request.contextPath}/admin/questions?subjectId=${s.subjectId}" class="block group h-full">
                            <div class="bg-white p-6 rounded-xl border border-neutral-200 shadow-sm hover:shadow-md hover:border-primary transition-all duration-200 h-full flex flex-col justify-between">
                                <div>
                                    <div class="flex items-start justify-between mb-4">
                                        <div class="w-12 h-12 rounded-lg bg-blue-50 text-blue-600 flex items-center justify-center">
                                            <i data-lucide="book" class="w-6 h-6"></i>
                                        </div>
                                        <span class="badge ${s.status == 'ACTIVE' ? 'badge-success' : 'badge-neutral'}">
                                            ${s.status == 'ACTIVE' ? 'Hoạt động' : 'Đã ẩn'}
                                        </span>
                                    </div>
                                    <h3 class="text-lg font-bold text-neutral-800 mb-1 group-hover:text-primary transition-colors">
                                        ${s.subjectName}
                                    </h3>
                                    <p class="text-sm text-muted font-mono bg-neutral-100 inline-block px-2 py-0.5 rounded">
                                        ${s.subjectCode}
                                    </p>
                                    <p class="text-sm text-neutral-500 mt-3 line-clamp-2">
                                        ${empty s.description ? 'Chưa có mô tả' : s.description}
                                    </p>
                                </div>
                                
                                <div class="mt-6 pt-4 border-t border-neutral-100 flex items-center justify-between">
                                    <span class="text-sm text-muted">Số lượng câu hỏi</span>
                                    <span class="text-lg font-bold text-primary">
                                        ${s.questionCount}
                                    </span>
                                </div>
                            </div>
                        </a>
                    </c:forEach>
                    
                    <!-- Empty State nếu chưa có môn học -->
                    <c:if test="${empty subjects}">
                        <div class="col-span-full text-center py-12 bg-white rounded-xl border border-dashed border-neutral-300">
                            <div class="text-neutral-400 mb-2">
                                <i data-lucide="folder-open" class="w-12 h-12 mx-auto"></i>
                            </div>
                            <h3 class="text-lg font-medium text-neutral-900">Chưa có môn học nào</h3>
                            <p class="text-muted mb-4">Vui lòng tạo môn học trước khi quản lý câu hỏi.</p>
                            <a href="${pageContext.request.contextPath}/admin/subjects?action=new" class="btn btn-primary">
                                Tạo môn học ngay
                            </a>
                        </div>
                    </c:if>
                </div>
            </div>
        </main>
    </div>

    <script>
        lucide.createIcons();
    </script>
</body>
</html>