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
                        <style>
                            .answer-item {
                                display: flex;
                                align-items: center;
                                gap: 8px;
                                padding: 6px 10px;
                                border-radius: 6px;
                                font-size: 14px;
                                border: 1px solid #e2e8f0;
                                background: white;
                            }

                            .answer-item.correct {
                                background: #dcfce7;
                                border-color: #86efac;
                            }

                            .answer-seq {
                                font-weight: 600;
                                color: #64748b;
                                min-width: 20px;
                            }

                            .answer-item.correct .answer-seq {
                                color: #16a34a;
                            }

                            .answer-text {
                                flex: 1;
                                color: #334155;
                            }

                            .answer-item.correct .answer-text {
                                color: #166534;
                            }
                        </style>
                    </head>

                    <body class="bg-neutral-light">
                        <div class="admin-layout">
                            <jsp:include page="/admin/includes/sidebar.jsp" />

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
                                    <c:if test="${not empty sessionScope.errorMessage}">
                                        <div class="alert alert-danger flex items-center gap-2 mb-4">
                                            <i data-lucide="alert-circle"></i> ${sessionScope.errorMessage}
                                        </div>
                                        <c:remove var="errorMessage" scope="session" />
                                    </c:if>

                                    <!-- Subject Info Card -->
                                    <c:if test="${not empty currentSubject}">
                                        <div class="card mb-4"
                                            style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white;">
                                            <div class="card-body">
                                                <div class="flex items-start justify-between">
                                                    <div class="flex items-center gap-4">
                                                        <div
                                                            style="width: 64px; height: 64px; background: rgba(255,255,255,0.2); border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 24px; font-weight: bold;">
                                                            ${fn:substring(currentSubject.subjectName, 0, 1)}
                                                        </div>
                                                        <div>
                                                            <div
                                                                style="font-size: 14px; opacity: 0.9; margin-bottom: 4px;">
                                                                Mã môn: <strong>${currentSubject.subjectCode}</strong>
                                                            </div>
                                                            <h2 style="font-size: 20px; font-weight: bold; margin: 0;">
                                                                ${currentSubject.subjectName}</h2>
                                                            <div
                                                                style="margin-top: 8px; font-size: 14px; display: flex; align-items: center; gap: 8px;">
                                                                <i data-lucide="file-question" class="w-4 h-4"></i>
                                                                <strong>${fn:length(questions)}</strong> câu hỏi trong
                                                                môn này
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <a href="${pageContext.request.contextPath}/admin/questions"
                                                        class="btn"
                                                        style="background: rgba(255,255,255,0.2); color: white; border: 1px solid rgba(255,255,255,0.3);">
                                                        <i data-lucide="arrow-left"></i> Chọn môn khác
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </c:if>

                                    <div class="page-header">
                                        <div>
                                            <c:if test="${empty currentSubject}">
                                                <h2 class="text-xl font-semibold">Tất cả câu hỏi (Tìm kiếm)</h2>
                                            </c:if>
                                        </div>

                                        <div class="flex gap-2">
                                            <a href="${pageContext.request.contextPath}/admin/questions?action=new${not empty currentSubject ? '&subjectId='.concat(currentSubject.subjectId) : ''}"
                                                class="btn btn-primary">
                                                <i data-lucide="plus"></i> Thêm câu hỏi
                                            </a>
                                        </div>
                                    </div>

                                    <!-- Filters -->
                                    <div class="filter-bar">
                                        <form action="${pageContext.request.contextPath}/admin/questions" method="get"
                                            <div class="filter-bar">
                                            <form action="${pageContext.request.contextPath}/admin/questions"
                                                method="get" class="flex gap-3 flex-wrap items-center">
                                                <input type="hidden" name="action" value="list">
                                                <c:if test="${not empty currentSubject}">
                                                    <input type="hidden" name="subjectId"
                                                        value="${currentSubject.subjectId}">
                                                </c:if>

                                                <div class="search-box flex-1 min-w-[250px]">
                                                    <span class="search-icon"><i data-lucide="search"></i></span>
                                                    <input type="text" name="keyword" value="${param.keyword}"
                                                        class="form-input" placeholder="Tìm nội dung, tags...">
                                                </div>

                                                <select name="level" class="form-select w-[150px]">
                                                    <option value="">-- Mức độ --</option>
                                                    <option value="EASY" ${param.level=='EASY' ? 'selected' : '' }>Dễ
                                                    </option>
                                                    <option value="MEDIUM" ${param.level=='MEDIUM' ? 'selected' : '' }>
                                                        Trung
                                                        bình</option>
                                                    <option value="HARD" ${param.level=='HARD' ? 'selected' : '' }>Khó
                                                    </option>
                                                </select>

                                                <select name="status" class="form-select w-[150px]">
                                                    <option value="">-- Trạng thái --</option>
                                                    <option value="ACTIVE" ${param.status=='ACTIVE' ? 'selected' : '' }>
                                                        Active</option>
                                                    <option value="INACTIVE" ${param.status=='INACTIVE' ? 'selected'
                                                        : '' }>
                                                        Inactive</option>
                                                </select>

                                                <button type="submit" class="btn btn-primary">
                                                    <i data-lucide="filter"></i> Lọc
                                                </button>
                                            </form>
                                    </div>
                                </div>

                                <!-- Questions List -->
                                <div class="space-y-4">
                                    <c:choose>
                                        <c:when test="${empty questions}">
                                            <div class="empty-state">
                                                <div class="empty-icon"><i data-lucide="inbox"></i></div>
                                                <h3>Không tìm thấy câu hỏi nào</h3>
                                                <p>Thử thay đổi bộ lọc hoặc thêm câu hỏi mới</p>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <c:forEach var="q" items="${questions}" varStatus="idx">
                                                <div
                                                    class="card p-4 hover:border-primary transition-colors border border-neutral-200">
                                                    <div class="flex justify-between items-start gap-4">
                                                        <div class="flex-1">
                                                            <!-- Question Number & Badges -->
                                                            <div class="flex items-center gap-2 mb-2">
                                                                <span
                                                                    class="text-sm font-bold text-gray-500">#${idx.count}</span>
                                                                <span
                                                                    class="badge ${q.level == 'EASY' ? 'badge-success' : q.level == 'HARD' ? 'badge-danger' : 'badge-warning'}">
                                                                    ${q.level == 'EASY' ? 'Dễ' : q.level == 'HARD' ?
                                                                    'Khó' : 'T.Bình'}
                                                                </span>
                                                                <span class="badge badge-neutral">${q.questionType
                                                                    == 'MULTI' ? 'Nhiều đáp án' : '1 đáp án'}</span>
                                                                <c:if test="${q.status == 'INACTIVE'}">
                                                                    <span class="badge badge-danger">Ẩn</span>
                                                                </c:if>
                                                                <span class="text-xs text-muted ml-2">${q.points}
                                                                    điểm</span>
                                                            </div>

                                                            <!-- Question Content -->
                                                            <div class="font-medium text-base mb-3"
                                                                style="line-height: 1.5;">${q.content}</div>

                                                            <!-- Answers Preview -->
                                                            </style>
                                                            <c:if test="${not empty q.answers}">
                                                                <div
                                                                    style="background: #f8fafc; border-radius: 8px; padding: 12px; margin-top: 8px;">
                                                                    <div
                                                                        style="font-size: 12px; color: #64748b; margin-bottom: 8px; font-weight: 500;">
                                                                        Đáp án (${fn:length(q.answers)}):</div>
                                                                    <div style="display: grid; gap: 6px;">
                                                                        <c:set var="letters" value="A,B,C,D,E,F,G,H" />
                                                                        <c:set var="letterArray"
                                                                            value="${fn:split(letters, ',')}" />
                                                                        <c:forEach var="ans" items="${q.answers}"
                                                                            varStatus="ansIdx">
                                                                            <div
                                                                                class="answer-item ${ans.correct ? 'correct' : ''}">
                                                                                <span
                                                                                    class="answer-seq">${letterArray[ansIdx.index]}.</span>
                                                                                <span
                                                                                    class="answer-text">${ans.content}</span>
                                                                                <c:if test="${ans.correct}">
                                                                                    <i data-lucide="check"
                                                                                        style="width: 16px; height: 16px; color: #16a34a;"></i>
                                                                                </c:if>
                                                                            </div>
                                                                        </c:forEach>
                                                                    </div>
                                                                </div>
                                                            </c:if>

                                                            <c:if test="${not empty q.tags}">
                                                                <div class="flex gap-2 mt-3">
                                                                    <c:forEach var="tag"
                                                                        items="${fn:split(q.tags, ',')}">
                                                                        <span
                                                                            class="text-xs bg-neutral-100 text-neutral-600 px-2 py-1 rounded">${tag}</span>
                                                                    </c:forEach>
                                                                </div>
                                                            </c:if>
                                                        </div>

                                                        <div class="flex flex-col gap-2">
                                                            <a href="${pageContext.request.contextPath}/admin/questions?action=edit&id=${q.questionId}"
                                                                class="btn btn-sm btn-ghost text-primary" title="Sửa">
                                                                <i data-lucide="edit-2"></i>
                                                            </a>
                                                            <button type="button"
                                                                class="btn btn-sm btn-ghost text-danger"
                                                                data-id="${q.questionId}" onclick="confirmDelete(this)"
                                                                title="Xóa">
                                                                <i data-lucide="trash-2"></i>
                                                            </button>
                                                        </div>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="mt-4 text-sm text-muted">
                                    Hiển thị <strong>${fn:length(questions)}</strong> câu hỏi
                                </div>
                        </div>
                        </main>
                        </div>

                        <!-- Delete Modal -->
                        <div class="modal-overlay" id="deleteModal">
                            <div class="modal-content">
                                <div class="modal-header">
                                    <h3 class="modal-title">Xác nhận xóa</h3>
                                    <button class="modal-close" onclick="closeModal()">&times;</button>
                                </div>
                                <div class="modal-body">
                                    <p>Bạn có chắc chắn muốn xóa câu hỏi này?</p>
                                    <p class="text-sm text-muted mt-2">Hành động này không thể hoàn tác.</p>
                                </div>
                                <div class="modal-footer">
                                    <button class="btn btn-ghost" onclick="closeModal()">Hủy</button>
                                    <a href="#" id="deleteLink" class="btn btn-danger">Xóa</a>
                                </div>
                            </div>
                        </div>

                        <script>
                            lucide.createIcons();

                            function confirmDelete(btn) {
                                const id = btn.getAttribute('data-id');
                                document.getElementById('deleteLink').href = '${pageContext.request.contextPath}/admin/questions?action=delete&id=' + id;
                                document.getElementById('deleteModal').classList.add('active');
                            }

                            function closeModal() {
                                document.getElementById('deleteModal').classList.remove('active');
                            }
                        </script>
                    </body>

                    </html>