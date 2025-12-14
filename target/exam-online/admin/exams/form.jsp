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
    <title>${isEdit ? 'Sửa' : 'Tạo'} Đề thi - Admin</title>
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
                <a href="${pageContext.request.contextPath}/admin/exams" class="nav-item active">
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
                <div class="flex items-center gap-4">
                    <a href="${pageContext.request.contextPath}/admin/exams" class="btn btn-ghost">
                        <i data-lucide="arrow-left"></i>
                    </a>
                    <h1 class="page-title">${isEdit ? 'Sửa' : 'Tạo'} Đề thi</h1>
                </div>
            </header>

            <div class="content-area">
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger flex items-center gap-2 mb-4">
                        <i data-lucide="alert-circle"></i> ${errorMessage}
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/admin/exams" method="post">
                    <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
                    <c:if test="${isEdit}">
                        <input type="hidden" name="examId" value="${exam.examId}">
                    </c:if>

                    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6" style="max-width: 1200px;">
                        <!-- Main Info -->
                        <div class="lg:col-span-2">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title flex items-center gap-2">
                                        <i data-lucide="file-text"></i> Thông tin đề thi
                                    </h3>
                                </div>
                                <div class="card-body">
                                    <div class="grid grid-cols-2 gap-4">
                                        <div class="form-group">
                                            <label class="form-label">Mã đề thi <span class="text-danger">*</span></label>
                                            <input type="text" name="examCode" value="${exam.examCode}" class="form-input"
                                                placeholder="VD: TOEIC001" required style="text-transform: uppercase;">
                                        </div>
                                        <div class="form-group">
                                            <label class="form-label">Môn học <span class="text-danger">*</span></label>
                                            <select name="subjectId" class="form-select" required>
                                                <option value="">-- Chọn môn --</option>
                                                <c:forEach var="s" items="${subjects}">
                                                    <option value="${s.subjectId}" ${exam.subjectId == s.subjectId ? 'selected' : ''}>${s.subjectName}</option>
                                                </c:forEach>
                                            </select>
                                        </div>
                                    </div>

                                    <div class="form-group">
                                        <label class="form-label">Tiêu đề <span class="text-danger">*</span></label>
                                        <input type="text" name="title" value="${exam.title}" class="form-input"
                                            placeholder="VD: Đề thi TOEIC Mini Test 1" required>
                                    </div>

                                    <div class="form-group">
                                        <label class="form-label">Mô tả</label>
                                        <textarea name="description" class="form-input" rows="3"
                                            placeholder="Mô tả ngắn về đề thi...">${exam.description}</textarea>
                                    </div>

                                    <div class="grid grid-cols-3 gap-4">
                                        <div class="form-group">
                                            <label class="form-label">Số câu hỏi</label>
                                            <input type="number" name="totalQuestions" value="${exam.totalQuestions > 0 ? exam.totalQuestions : 20}" 
                                                class="form-input" min="1" max="200">
                                        </div>
                                        <div class="form-group">
                                            <label class="form-label">Thời gian (phút)</label>
                                            <input type="number" name="duration" value="${exam.duration > 0 ? exam.duration : 60}" 
                                                class="form-input" min="5" max="300">
                                        </div>
                                        <div class="form-group">
                                            <label class="form-label">Điểm đạt</label>
                                            <input type="number" name="passScore" value="${exam.passScore > 0 ? exam.passScore : 5}" 
                                                class="form-input" min="0" max="10" step="0.5">
                                        </div>
                                    </div>

                                    <div class="grid grid-cols-2 gap-4">
                                        <div class="form-group">
                                            <label class="form-label">Thời gian bắt đầu</label>
                                            <input type="datetime-local" name="startTime" class="form-input" 
                                                value="<c:if test='${not empty exam.startTime}'><fmt:formatDate value='${exam.startTime}' pattern='yyyy-MM-dd'/><![CDATA[T]]><fmt:formatDate value='${exam.startTime}' pattern='HH:mm'/></c:if>">
                                        </div>
                                        <div class="form-group">
                                            <label class="form-label">Thời gian kết thúc</label>
                                            <input type="datetime-local" name="endTime" class="form-input"
                                                value="<c:if test='${not empty exam.endTime}'><fmt:formatDate value='${exam.endTime}' pattern='yyyy-MM-dd'/><![CDATA[T]]><fmt:formatDate value='${exam.endTime}' pattern='HH:mm'/></c:if>">
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Settings -->
                        <div class="lg:col-span-1">
                            <div class="card">
                                <div class="card-header">
                                    <h3 class="card-title flex items-center gap-2">
                                        <i data-lucide="settings"></i> Cài đặt
                                    </h3>
                                </div>
                                <div class="card-body">
                                    <div class="form-group">
                                        <label class="flex items-center gap-2 cursor-pointer">
                                            <input type="checkbox" name="shuffleQuestions" value="true" class="form-checkbox"
                                                ${exam.shuffleQuestions ? 'checked' : ''}>
                                            <span>Xáo trộn câu hỏi</span>
                                        </label>
                                    </div>
                                    <div class="form-group">
                                        <label class="flex items-center gap-2 cursor-pointer">
                                            <input type="checkbox" name="shuffleAnswers" value="true" class="form-checkbox"
                                                ${exam.shuffleAnswers ? 'checked' : ''}>
                                            <span>Xáo trộn đáp án</span>
                                        </label>
                                    </div>
                                    <div class="form-group">
                                        <label class="flex items-center gap-2 cursor-pointer">
                                            <input type="checkbox" name="showResult" value="true" class="form-checkbox"
                                                ${exam.showResult ? 'checked' : ''}>
                                            <span>Hiện kết quả ngay</span>
                                        </label>
                                    </div>
                                    <div class="form-group">
                                        <label class="flex items-center gap-2 cursor-pointer">
                                            <input type="checkbox" name="showAnswers" value="true" class="form-checkbox"
                                                ${exam.showAnswers ? 'checked' : ''}>
                                            <span>Hiển thị đáp án</span>
                                        </label>
                                    </div>
                                    <div class="form-group mt-4">
                                        <label class="form-label">Số lần thi tối đa</label>
                                        <input type="number" name="maxAttempts" value="${exam.maxAttempts > 0 ? exam.maxAttempts : 1}" 
                                            class="form-input" min="1" max="10">
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Mật khẩu phòng thi</label>
                                        <input type="text" name="password" value="${exam.password}" 
                                            class="form-input" placeholder="Để trống nếu không cần">
                                        <span class="text-xs text-muted">Sinh viên cần nhập mật khẩu để vào phòng thi</span>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Trạng thái</label>
                                        <select name="status" class="form-select">
                                            <option value="DRAFT" ${exam.status == 'DRAFT' || empty exam.status ? 'selected' : ''}>Nháp</option>
                                            <option value="PUBLISHED" ${exam.status == 'PUBLISHED' ? 'selected' : ''}>Công bố</option>
                                            <option value="CLOSED" ${exam.status == 'CLOSED' ? 'selected' : ''}>Đã đóng</option>
                                        </select>
                                    </div>
                                </div>
                            </div>

                            <div class="card mt-4">
                                <div class="card-header">
                                    <h3 class="card-title flex items-center gap-2">
                                        <i data-lucide="users"></i> Gán lớp
                                    </h3>
                                </div>
                                <div class="card-body">
                                    <div class="max-h-48 overflow-y-auto">
                                        <c:forEach var="c" items="${classes}">
                                            <label class="flex items-center gap-2 p-2 hover:bg-neutral-light rounded cursor-pointer">
                                                <input type="checkbox" name="classIds" value="${c.classId}" class="form-checkbox"
                                                    ${fn:contains(assignedClasses, c.classId) ? 'checked' : ''}>
                                                <span>${c.className}</span>
                                            </label>
                                        </c:forEach>
                                    </div>
                                </div>
                            </div>

                            <!-- Manual Question Selection -->
                            <div class="card mt-4">
                                <div class="card-header flex justify-between items-center">
                                    <h3 class="card-title flex items-center gap-2">
                                        <i data-lucide="file-question"></i> Chọn câu hỏi thủ công
                                    </h3>
                                    <span class="badge badge-primary" id="selectedCount">0 câu hỏi đã chọn</span>
                                </div>
                                <div class="card-body">
                                    <p class="text-sm text-muted mb-3">Chọn câu hỏi từ ngân hàng câu hỏi để thêm vào đề thi. Câu hỏi sẽ được lọc theo môn học đã chọn ở trên.</p>
                                    
                                    <div id="questionSelectionArea">
                                        <div class="text-center py-4 text-muted">
                                            <i data-lucide="info" class="w-6 h-6 mx-auto mb-2"></i>
                                            <p>Vui lòng chọn môn học trước để xem danh sách câu hỏi</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="flex items-center gap-3 mt-6">
                        <button type="submit" class="btn btn-primary">
                            <i data-lucide="save"></i> ${isEdit ? 'Cập nhật' : 'Tạo đề thi'}
                        </button>
                        <a href="${pageContext.request.contextPath}/admin/exams" class="btn btn-ghost">Hủy</a>
                    </div>
                </form>
            </div>
        </main>
    </div>

    <script>
        lucide.createIcons();
        
        const selectedQuestions = new Set();
        
        // Load when subject changes
        document.querySelector('select[name="subjectId"]').addEventListener('change', function() {
            loadQuestions(this.value);
        });
        
        // Load on page load if editing
        window.addEventListener('DOMContentLoaded', function() {
            const subjectId = document.querySelector('select[name="subjectId"]').value;
            if (subjectId) {
                loadQuestions(subjectId);
            }
            
            // Pre-select existing questions if editing
            <c:if test="${not empty examQuestions}">
                <c:forEach var="q" items="${examQuestions}">
                    selectedQuestions.add(${q.questionId});
                </c:forEach>
            </c:if>
        });
        
        function loadQuestions(subjectId) {
            if (!subjectId) {
                document.getElementById('questionSelectionArea').innerHTML = 
                    '<div class="text-center py-4 text-muted"><i data-lucide="info" class="w-6 h-6 mx-auto mb-2"></i><p>Vui lòng chọn môn học trước</p></div>';
                lucide.createIcons();
                return;
            }
            
            document.getElementById('questionSelectionArea').innerHTML = '<div class="text-center py-4"><i data-lucide="loader-2" class="w-6 h-6 mx-auto animate-spin"></i> Đang tải...</div>';
            
            fetch('${pageContext.request.contextPath}/admin/questions?action=getBySubject&subjectId=' + subjectId)
                .then(res => res.json())
                .then(questions => {
                    if (questions.length === 0) {
                        document.getElementById('questionSelectionArea').innerHTML = 
                            '<div class="text-center py-4 text-muted"><i data-lucide="inbox" class="w-6 h-6 mx-auto mb-2"></i><p>Không có câu hỏi nào trong môn này</p></div>';
                        lucide.createIcons();
                        return;
                    }
                    
                    let html = '<div class="max-h-64 overflow-y-auto space-y-2">';
                    questions.forEach((q, idx) => {
                        const isSelected = selectedQuestions.has(q.questionId);
                        html += '<label class="flex items-start gap-3 p-3 border rounded-lg cursor-pointer hover:bg-gray-50 ' + (isSelected ? 'bg-green-50 border-green-300' : '') + '">' +
                            '<input type="checkbox" name="questionIds" value="' + q.questionId + '" class="form-checkbox mt-1" ' + (isSelected ? 'checked' : '') + ' onchange="toggleQuestion(' + q.questionId + ', this)">' +
                            '<div class="flex-1">' +
                                '<div class="flex items-center gap-2 mb-1">' +
                                    '<span class="text-xs font-bold text-gray-400">#' + (idx+1) + '</span>' +
                                    '<span class="badge ' + (q.level === 'EASY' ? 'badge-success' : q.level === 'HARD' ? 'badge-danger' : 'badge-warning') + '">' + 
                                        (q.level === 'EASY' ? 'Dễ' : q.level === 'HARD' ? 'Khó' : 'T.Bình') + '</span>' +
                                    '<span class="text-xs text-muted">' + q.points + ' điểm</span>' +
                                '</div>' +
                                '<div class="text-sm">' + q.content.substring(0, 150) + (q.content.length > 150 ? '...' : '') + '</div>' +
                            '</div>' +
                        '</label>';
                    });
                    html += '</div>';
                    html += '<div class="mt-3 flex gap-2"><button type="button" onclick="selectAll()" class="btn btn-sm btn-outline-primary">Chọn tất cả</button><button type="button" onclick="deselectAll()" class="btn btn-sm btn-ghost">Bỏ chọn tất cả</button></div>';
                    
                    document.getElementById('questionSelectionArea').innerHTML = html;
                    updateSelectedCount();
                    lucide.createIcons();
                })
                .catch(err => {
                    document.getElementById('questionSelectionArea').innerHTML = '<div class="alert alert-danger">Lỗi tải câu hỏi: ' + err.message + '</div>';
                });
        }
        
        function toggleQuestion(id, checkbox) {
            if (checkbox.checked) {
                selectedQuestions.add(id);
                checkbox.closest('label').classList.add('bg-green-50', 'border-green-300');
            } else {
                selectedQuestions.delete(id);
                checkbox.closest('label').classList.remove('bg-green-50', 'border-green-300');
            }
            updateSelectedCount();
        }
        
        function selectAll() {
            document.querySelectorAll('input[name="questionIds"]').forEach(cb => {
                cb.checked = true;
                selectedQuestions.add(parseInt(cb.value));
                cb.closest('label').classList.add('bg-green-50', 'border-green-300');
            });
            updateSelectedCount();
        }
        
        function deselectAll() {
            document.querySelectorAll('input[name="questionIds"]').forEach(cb => {
                cb.checked = false;
                selectedQuestions.delete(parseInt(cb.value));
                cb.closest('label').classList.remove('bg-green-50', 'border-green-300');
            });
            updateSelectedCount();
        }
        
        function updateSelectedCount() {
            const count = document.querySelectorAll('input[name="questionIds"]:checked').length;
            document.getElementById('selectedCount').textContent = count + ' câu hỏi đã chọn';
        }
    </script>
</body>
</html>