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
                            <title>${isEdit ? 'Sửa' : 'Tạo'} Đề thi - Admin</title>
                            <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
                            <script src="https://unpkg.com/lucide@latest"></script>
                        </head>

                        <body class="bg-neutral-light">
                            <div class="admin-layout">
                                <!-- Sidebar -->
                                <jsp:include page="/admin/includes/sidebar.jsp" />

                                <main class="main-content">
                                    <header class="top-header">
                                        <div class="flex items-center gap-4">
                                            <a href="${pageContext.request.contextPath}/admin/exams"
                                                class="btn btn-ghost">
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

                                            <div style="display: flex; flex-wrap: wrap; gap: 24px;">
                                                <!-- Main Info (Left Column) -->
                                                <div style="flex: 2; min-width: 400px;">
                                                    <div class="card">
                                                        <div class="card-header">
                                                            <h3 class="card-title flex items-center gap-2">
                                                                <i data-lucide="file-text"></i> Thông tin đề thi
                                                            </h3>
                                                        </div>
                                                        <div class="card-body">
                                                            <div
                                                                style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                                                                <div class="form-group">
                                                                    <label class="form-label">Mã đề thi <span
                                                                            class="text-danger">*</span></label>
                                                                    <input type="text" name="examCode"
                                                                        value="${exam.examCode}" class="form-input"
                                                                        placeholder="VD: TOEIC001" required
                                                                        style="text-transform: uppercase;">
                                                                </div>
                                                                <div class="form-group">
                                                                    <label class="form-label">Môn học <span
                                                                            class="text-danger">*</span></label>
                                                                    <select name="subjectId" class="form-select"
                                                                        required>
                                                                        <option value="">-- Chọn môn --</option>
                                                                        <c:forEach var="s" items="${subjects}">
                                                                            <option value="${s.subjectId}"
                                                                                ${exam.subjectId==s.subjectId
                                                                                ? 'selected' : '' }>${s.subjectName}
                                                                            </option>
                                                                        </c:forEach>
                                                                    </select>
                                                                </div>
                                                            </div>

                                                            <div class="form-group">
                                                                <label class="form-label">Tiêu đề <span
                                                                        class="text-danger">*</span></label>
                                                                <input type="text" name="title" value="${exam.title}"
                                                                    class="form-input"
                                                                    placeholder="VD: Đề thi TOEIC Mini Test 1" required>
                                                            </div>

                                                            <div class="form-group">
                                                                <label class="form-label">Mô tả</label>
                                                                <textarea name="description" class="form-input" rows="3"
                                                                    placeholder="Mô tả ngắn về đề thi...">${exam.description}</textarea>
                                                            </div>

                                                            <div
                                                                style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 16px;">
                                                                <div class="form-group">
                                                                    <label class="form-label">Số câu hỏi</label>
                                                                    <input type="number" name="totalQuestions"
                                                                        value="${exam.totalQuestions > 0 ? exam.totalQuestions : 20}"
                                                                        class="form-input" min="1" max="200">
                                                                </div>
                                                                <div class="form-group">
                                                                    <label class="form-label">Thời gian (phút)</label>
                                                                    <input type="number" name="duration"
                                                                        value="${exam.duration > 0 ? exam.duration : 60}"
                                                                        class="form-input" min="5" max="300">
                                                                </div>
                                                                <div class="form-group">
                                                                    <label class="form-label">Điểm đạt</label>
                                                                    <input type="number" name="passScore"
                                                                        value="${exam.passScore > 0 ? exam.passScore : 5}"
                                                                        class="form-input" min="0" max="10" step="0.5">
                                                                </div>
                                                            </div>

                                                            <div
                                                                style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                                                                <div class="form-group">
                                                                    <label class="form-label">Thời gian bắt đầu</label>
                                                                    <c:set var="startTimeValue" value="" />
                                                                    <c:if test="${not empty exam.startTime}">
                                                                        <fmt:formatDate var="startDatePart"
                                                                            value="${exam.startTime}"
                                                                            pattern="yyyy-MM-dd" />
                                                                        <fmt:formatDate var="startTimePart"
                                                                            value="${exam.startTime}" pattern="HH:mm" />
                                                                        <c:set var="startTimeValue"
                                                                            value="${startDatePart}T${startTimePart}" />
                                                                    </c:if>
                                                                    <input type="datetime-local" name="startTime"
                                                                        class="form-input" value="${startTimeValue}">
                                                                </div>
                                                                <div class="form-group">
                                                                    <label class="form-label">Thời gian kết thúc</label>
                                                                    <c:set var="endTimeValue" value="" />
                                                                    <c:if test="${not empty exam.endTime}">
                                                                        <fmt:formatDate var="endDatePart"
                                                                            value="${exam.endTime}"
                                                                            pattern="yyyy-MM-dd" />
                                                                        <fmt:formatDate var="endTimePart"
                                                                            value="${exam.endTime}" pattern="HH:mm" />
                                                                        <c:set var="endTimeValue"
                                                                            value="${endDatePart}T${endTimePart}" />
                                                                    </c:if>
                                                                    <input type="datetime-local" name="endTime"
                                                                        class="form-input" value="${endTimeValue}">
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <!-- Manual Question Selection - 2 Column Layout -->
                                                    <div class="card" style="margin-top: 16px;">
                                                        <div class="card-header"
                                                            style="display: flex; justify-content: space-between; align-items: center;">
                                                            <h3 class="card-title flex items-center gap-2">
                                                                <i data-lucide="file-question"></i> Chọn câu hỏi
                                                            </h3>
                                                            <span class="badge badge-primary" id="selectedCount">0 câu
                                                                hỏi đã chọn</span>
                                                        </div>
                                                        <div class="card-body">
                                                            <!-- Search and Filter Bar -->
                                                            <div
                                                                style="display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 16px;">
                                                                <div
                                                                    style="flex: 1; min-width: 200px; position: relative;">
                                                                    <input type="text" id="questionSearch"
                                                                        placeholder="Tìm nội dung câu hỏi..."
                                                                        class="form-input" style="padding-left: 36px;">
                                                                    <i data-lucide="search"
                                                                        style="position: absolute; left: 12px; top: 50%; transform: translateY(-50%); width: 16px; height: 16px; color: #9ca3af;"></i>
                                                                </div>
                                                                <div style="width: 150px;">
                                                                    <select id="questionLevel" class="form-select">
                                                                        <option value="">-- Mức độ --</option>
                                                                        <option value="EASY">Dễ</option>
                                                                        <option value="MEDIUM">Trung bình</option>
                                                                        <option value="HARD">Khó</option>
                                                                    </select>
                                                                </div>
                                                            </div>

                                                            <!-- 2-Column Layout -->
                                                            <div
                                                                style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; min-height: 400px;">
                                                                <!-- Left Column: Available Questions -->
                                                                <div
                                                                    style="border: 1px solid #e5e7eb; border-radius: 8px; display: flex; flex-direction: column; background: #f9fafb;">
                                                                    <div
                                                                        style="padding: 12px; border-bottom: 1px solid #e5e7eb; background: white; border-radius: 8px 8px 0 0;">
                                                                        <div
                                                                            style="display: flex; justify-content: space-between; align-items: center;">
                                                                            <span
                                                                                style="font-weight: 600; color: #374151;"><i
                                                                                    data-lucide="database"
                                                                                    style="width: 16px; height: 16px; display: inline; vertical-align: middle; margin-right: 6px;"></i>Ngân
                                                                                hàng câu hỏi</span>
                                                                            <span
                                                                                style="font-size: 12px; color: #6b7280;"
                                                                                id="sourceCount">0 kết quả</span>
                                                                        </div>
                                                                    </div>
                                                                    <div id="sourceList"
                                                                        style="flex: 1; overflow-y: auto; padding: 8px; max-height: 350px;">
                                                                        <div
                                                                            style="text-align: center; padding: 32px 16px; color: #6b7280;">
                                                                            <i data-lucide="info"
                                                                                style="width: 32px; height: 32px; margin: 0 auto 8px auto; display: block; opacity: 0.5;"></i>
                                                                            <p>Vui lòng chọn môn học để tải câu hỏi</p>
                                                                        </div>
                                                                    </div>
                                                                    <div
                                                                        style="padding: 8px; border-top: 1px solid #e5e7eb; background: white; text-align: center; font-size: 11px; color: #9ca3af; border-radius: 0 0 8px 8px;">
                                                                        Click vào câu hỏi để thêm →
                                                                    </div>
                                                                </div>

                                                                <!-- Right Column: Selected Questions -->
                                                                <div
                                                                    style="border: 2px solid #667eea; border-radius: 8px; display: flex; flex-direction: column; background: white;">
                                                                    <div
                                                                        style="padding: 12px; border-bottom: 1px solid #e0e7ff; background: linear-gradient(135deg, #667eea10 0%, #764ba210 100%);">
                                                                        <div
                                                                            style="display: flex; justify-content: space-between; align-items: center;">
                                                                            <span
                                                                                style="font-weight: 600; color: #667eea;"><i
                                                                                    data-lucide="check-circle"
                                                                                    style="width: 16px; height: 16px; display: inline; vertical-align: middle; margin-right: 6px;"></i>Đã
                                                                                chọn</span>
                                                                            <button type="button"
                                                                                onclick="removeAllQuestions()"
                                                                                style="font-size: 11px; color: #ef4444; background: none; border: none; cursor: pointer;">Xóa
                                                                                hết</button>
                                                                        </div>
                                                                        <div
                                                                            style="margin-top: 8px; font-size: 12px; color: #667eea; display: flex; justify-content: space-between;">
                                                                            <span id="totalPointsDisplay">Tổng điểm:
                                                                                0</span>
                                                                            <span id="totalQuestionsDisplay">Số câu:
                                                                                0</span>
                                                                        </div>
                                                                    </div>
                                                                    <div id="targetList"
                                                                        style="flex: 1; overflow-y: auto; padding: 8px; max-height: 350px;">
                                                                        <div
                                                                            style="text-align: center; padding: 32px 16px; color: #9ca3af;">
                                                                            <i data-lucide="check-square"
                                                                                style="width: 32px; height: 32px; margin: 0 auto 8px auto; display: block; opacity: 0.5;"></i>
                                                                            <p style="font-size: 13px;">Chưa có câu hỏi
                                                                                nào</p>
                                                                        </div>
                                                                    </div>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>

                                                <!-- Settings (Right Column) -->
                                                <div style="flex: 1; min-width: 300px;">
                                                    <div class="card">
                                                        <div class="card-header">
                                                            <h3 class="card-title flex items-center gap-2">
                                                                <i data-lucide="settings"></i> Cài đặt
                                                            </h3>
                                                        </div>
                                                        <div class="card-body">
                                                            <div class="form-group">
                                                                <label
                                                                    style="display: flex; align-items: center; gap: 8px; cursor: pointer;">
                                                                    <input type="checkbox" name="shuffleQuestions"
                                                                        value="true" class="form-checkbox"
                                                                        ${exam.shuffleQuestions ? 'checked' : '' }>
                                                                    <span>Xáo trộn câu hỏi</span>
                                                                </label>
                                                            </div>
                                                            <div class="form-group">
                                                                <label
                                                                    style="display: flex; align-items: center; gap: 8px; cursor: pointer;">
                                                                    <input type="checkbox" name="shuffleAnswers"
                                                                        value="true" class="form-checkbox"
                                                                        ${exam.shuffleAnswers ? 'checked' : '' }>
                                                                    <span>Xáo trộn đáp án</span>
                                                                </label>
                                                            </div>
                                                            <div class="form-group">
                                                                <label
                                                                    style="display: flex; align-items: center; gap: 8px; cursor: pointer;">
                                                                    <input type="checkbox" name="showResult"
                                                                        value="true" class="form-checkbox"
                                                                        ${exam.showResult ? 'checked' : '' }>
                                                                    <span>Hiện kết quả ngay</span>
                                                                </label>
                                                            </div>
                                                            <div class="form-group">
                                                                <label
                                                                    style="display: flex; align-items: center; gap: 8px; cursor: pointer;">
                                                                    <input type="checkbox" name="showAnswers"
                                                                        value="true" class="form-checkbox"
                                                                        ${exam.showAnswers ? 'checked' : '' }>
                                                                    <span>Hiển thị đáp án</span>
                                                                </label>
                                                            </div>
                                                            <div class="form-group" style="margin-top: 16px;">
                                                                <label class="form-label">Số lần thi tối đa</label>
                                                                <input type="number" name="maxAttempts"
                                                                    value="${exam.maxAttempts > 0 ? exam.maxAttempts : 1}"
                                                                    class="form-input" min="1" max="10">
                                                            </div>
                                                            <div class="form-group">
                                                                <label class="form-label">Mật khẩu phòng thi</label>
                                                                <input type="text" name="password"
                                                                    value="${exam.password}" class="form-input"
                                                                    placeholder="Để trống nếu không cần">
                                                                <span style="font-size: 12px; color: #6b7280;">Sinh viên
                                                                    cần nhập mật khẩu để vào phòng thi</span>
                                                            </div>
                                                            <div class="form-group">
                                                                <label class="form-label">Trạng thái</label>
                                                                <select name="status" class="form-select">
                                                                    <option value="DRAFT" ${exam.status=='DRAFT' ||
                                                                        empty exam.status ? 'selected' : '' }>Nháp
                                                                    </option>
                                                                    <option value="PUBLISHED" ${exam.status=='PUBLISHED'
                                                                        ? 'selected' : '' }>Công bố</option>
                                                                    <option value="CLOSED" ${exam.status=='CLOSED'
                                                                        ? 'selected' : '' }>Đã đóng</option>
                                                                </select>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <div class="card" style="margin-top: 16px;">
                                                        <div class="card-header">
                                                            <h3 class="card-title flex items-center gap-2">
                                                                <i data-lucide="users"></i> Gán lớp
                                                            </h3>
                                                        </div>
                                                        <div class="card-body">
                                                            <div style="max-height: 200px; overflow-y: auto;">
                                                                <c:forEach var="c" items="${classes}">
                                                                    <label
                                                                        style="display: flex; align-items: center; gap: 8px; padding: 8px; border-radius: 4px; cursor: pointer;"
                                                                        onmouseover="this.style.background='#f3f4f6'"
                                                                        onmouseout="this.style.background='transparent'">
                                                                        <input type="checkbox" name="classIds"
                                                                            value="${c.classId}" class="form-checkbox"
                                                                            ${fn:contains(assignedClasses, c.classId)
                                                                            ? 'checked' : '' }>
                                                                        <span>${c.className}</span>
                                                                    </label>
                                                                </c:forEach>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="flex items-center gap-3 mt-6">
                                                <button type="submit" class="btn btn-primary">
                                                    <i data-lucide="save"></i> ${isEdit ? 'Cập nhật' : 'Tạo đề thi'}
                                                </button>
                                                <a href="${pageContext.request.contextPath}/admin/exams"
                                                    class="btn btn-ghost">Hủy</a>
                                            </div>
                                        </form>
                                    </div>
                                </main>
                            </div>

                            <script>
                                lucide.createIcons();

                                // ==========================================
                                // QUẢN LÝ DỮ LIỆU
                                // ==========================================
                                const selectedQuestionsMap = new Map();
                                let currentSourceQuestions = [];
                                let searchTimeout;

                                // ==========================================
                                // KHỞI TẠO (QUAN TRỌNG NHẤT)
                                // ==========================================
                                window.addEventListener('DOMContentLoaded', function () {

                                    // 1. LOGIC SỬA: Đổ dữ liệu trực tiếp vào Map (Không chờ API)
                                    // Dùng JSTL để render dữ liệu ngay trong HTML
                                    <c:if test="${not empty examQuestions}">
                                        <c:forEach var="q" items="${examQuestions}">
                                            selectedQuestionsMap.set(${q.questionId}, {
                                                id: ${q.questionId},
                                            // Sử dụng backticks (`) để bao chuỗi và escape các ký tự đặc biệt
                                            content: `<c:out value="${fn:replace(q.content, '`', '')}" escapeXml="false" />`,
                                            level: '${q.level}',
                                            points: ${q.points}
                                            });
                                        </c:forEach>
                                        // Vẽ ngay lập tức cột bên phải
                                        renderTargetList();
                                        updateSelectedCount();
                                    </c:if>

                                    // 2. Sau đó mới load danh sách nguồn (Cột trái)
                                    const subjectId = document.querySelector('select[name="subjectId"]').value;
                                    if (subjectId && subjectId !== '0') {
                                        loadSourceQuestions(subjectId);
                                    }
                                });

                                // ==========================================
                                // SỰ KIỆN (EVENTS)
                                // ==========================================
                                document.querySelector('select[name="subjectId"]').addEventListener('change', function () {
                                    if (selectedQuestionsMap.size > 0) {
                                        if (!confirm("Đổi môn học sẽ xóa các câu hỏi đã chọn. Tiếp tục?")) {
                                            return;
                                        }
                                        selectedQuestionsMap.clear();
                                        renderTargetList();
                                        updateSelectedCount();
                                    }
                                    loadSourceQuestions(this.value);
                                });

                                document.getElementById('questionSearch').addEventListener('input', function () {
                                    clearTimeout(searchTimeout);
                                    searchTimeout = setTimeout(() => {
                                        loadSourceQuestions(document.querySelector('select[name="subjectId"]').value);
                                    }, 400);
                                });

                                document.getElementById('questionLevel').addEventListener('change', function () {
                                    loadSourceQuestions(document.querySelector('select[name="subjectId"]').value);
                                });

                                // ==========================================
                                // HÀM LOAD & RENDER
                                // ==========================================
                                function loadSourceQuestions(subjectId) {
                                    const keyword = document.getElementById('questionSearch').value;
                                    const level = document.getElementById('questionLevel').value;
                                    const listEl = document.getElementById('sourceList');

                                    if (!subjectId || subjectId === '0') {
                                        listEl.innerHTML = '<div style="text-align: center; padding: 32px 16px; color: #6b7280;"><p>Vui lòng chọn môn học</p></div>';
                                        return;
                                    }

                                    listEl.innerHTML = '<div style="text-align: center; padding: 24px;"><i data-lucide="loader-2" style="animation: spin 1s linear infinite;"></i> Đang tải...</div>';
                                    lucide.createIcons();

                                    let url = '${pageContext.request.contextPath}/admin/questions?action=getBySubject&subjectId=' + subjectId;
                                    if (keyword) url += '&keyword=' + encodeURIComponent(keyword);
                                    if (level) url += '&level=' + level;

                                    fetch(url)
                                        .then(res => res.json())
                                        .then(data => {
                                            currentSourceQuestions = data.map(q => ({
                                                id: q.questionId,
                                                content: q.content || '',
                                                level: q.level || 'MEDIUM',
                                                points: q.points || 1
                                            }));

                                            // Chỉ vẽ cột trái, không can thiệp cột phải
                                            renderSourceList();
                                        })
                                        .catch(err => {
                                            listEl.innerHTML = '<div style="text-align: center; padding: 16px; color: #ef4444;">Lỗi tải dữ liệu</div>';
                                            console.error(err);
                                        });
                                }

                                function renderSourceList() {
                                    const listEl = document.getElementById('sourceList');
                                    const countEl = document.getElementById('sourceCount');

                                    // Lọc bỏ những câu đã nằm bên phải (selectedQuestionsMap)
                                    const displayList = currentSourceQuestions.filter(q => !selectedQuestionsMap.has(q.id));

                                    countEl.textContent = displayList.length + ' kết quả';

                                    if (displayList.length === 0) {
                                        listEl.innerHTML = '<div style="text-align: center; padding: 32px 16px; color: #6b7280;">Không có câu hỏi hoặc đã chọn hết</div>';
                                        return;
                                    }

                                    let html = '';
                                    displayList.forEach(q => {
                                        const badgeClass = q.level === 'EASY' ? 'badge-success' : q.level === 'HARD' ? 'badge-danger' : 'badge-warning';
                                        const levelName = q.level === 'EASY' ? 'Dễ' : q.level === 'HARD' ? 'Khó' : 'TB';
                                        const preview = escapeHtml(q.content).substring(0, 100) + (q.content.length > 100 ? '...' : '');

                                        html += '<div onclick="selectQuestion(' + q.id + ')" style="background: white; padding: 10px 12px; margin-bottom: 6px; border-radius: 6px; border: 1px solid #e5e7eb; cursor: pointer;" onmouseover="this.style.borderColor=\'#667eea\'" onmouseout="this.style.borderColor=\'#e5e7eb\'">' +
                                            '<div style="display: flex; gap: 6px; margin-bottom: 4px;">' +
                                            '<span class="badge ' + badgeClass + '" style="font-size: 10px;">' + levelName + '</span>' +
                                            '<span style="font-size: 11px; color: #6b7280;">' + q.points + 'đ</span>' +
                                            '<span style="margin-left: auto; color: #667eea; font-size: 11px;">+ Thêm</span>' +
                                            '</div>' +
                                            '<div style="font-size: 13px; color: #374151;">' + preview + '</div>' +
                                            '</div>';
                                    });
                                    listEl.innerHTML = html;
                                }

                                function renderTargetList() {
                                    const listEl = document.getElementById('targetList');
                                    const questions = Array.from(selectedQuestionsMap.values());
                                    let totalPoints = 0;

                                    document.getElementById('totalQuestionsDisplay').textContent = 'Số câu: ' + questions.length;

                                    if (questions.length === 0) {
                                        listEl.innerHTML = '<div style="text-align: center; padding: 32px 16px; color: #9ca3af;"><i data-lucide="check-square" style="width: 32px; height: 32px; margin: 0 auto 8px; display: block; opacity: 0.5;"></i><p>Chưa có câu hỏi nào</p></div>';
                                        document.getElementById('totalPointsDisplay').textContent = 'Tổng điểm: 0';
                                        lucide.createIcons();
                                        updateTotalQuestionsInput(0);
                                        return;
                                    }

                                    let html = '';
                                    questions.forEach((q, i) => {
                                        totalPoints += q.points;
                                        const badgeClass = q.level === 'EASY' ? 'badge-success' : q.level === 'HARD' ? 'badge-danger' : 'badge-warning';
                                        const levelName = q.level === 'EASY' ? 'Dễ' : q.level === 'HARD' ? 'Khó' : 'TB';
                                        const preview = escapeHtml(q.content).substring(0, 80) + (q.content.length > 80 ? '...' : '');

                                        html += '<div style="background: white; padding: 10px 12px; margin-bottom: 6px; border-radius: 6px; border: 1px solid #e0e7ff; border-left: 3px solid #667eea; position: relative;">' +
                                            '<div style="display: flex; gap: 6px; margin-bottom: 4px;">' +
                                            '<span style="font-size: 11px; font-weight: 600; color: #667eea;">Câu ' + (i + 1) + '</span>' +
                                            '<span class="badge ' + badgeClass + '" style="font-size: 10px;">' + levelName + '</span>' +
                                            '<span style="font-size: 11px; color: #6b7280;">' + q.points + 'đ</span>' +
                                            '</div>' +
                                            '<div style="font-size: 13px; color: #374151; padding-right: 24px;">' + preview + '</div>' +
                                            '<button type="button" onclick="deselectQuestion(' + q.id + ')" style="position: absolute; right: 8px; top: 8px; background: none; border: none; color: #9ca3af; cursor: pointer;" title="Xóa">&times;</button>' +
                                            '</div>';
                                    });
                                    listEl.innerHTML = html;
                                    document.getElementById('totalPointsDisplay').textContent = 'Tổng điểm: ' + totalPoints.toFixed(1);

                                    updateTotalQuestionsInput(questions.length);

                                    lucide.createIcons();
                                }

                                function updateTotalQuestionsInput(count) {
                                    const input = document.querySelector('input[name="totalQuestions"]');
                                    if (input) input.value = count;
                                }

                                // ==========================================
                                // ACTIONS
                                // ==========================================
                                function selectQuestion(id) {
                                    const q = currentSourceQuestions.find(x => x.id === id);
                                    if (q) {
                                        selectedQuestionsMap.set(id, q);
                                        renderSourceList();
                                        renderTargetList();
                                        updateSelectedCount();
                                    }
                                }

                                function deselectQuestion(id) {
                                    selectedQuestionsMap.delete(id);
                                    renderSourceList();
                                    renderTargetList();
                                    updateSelectedCount();
                                }

                                function removeAllQuestions() {
                                    if (selectedQuestionsMap.size > 0 && confirm('Xóa tất cả câu hỏi đã chọn?')) {
                                        selectedQuestionsMap.clear();
                                        renderSourceList();
                                        renderTargetList();
                                        updateSelectedCount();
                                    }
                                }

                                function updateSelectedCount() {
                                    document.getElementById('selectedCount').textContent = selectedQuestionsMap.size + ' câu hỏi đã chọn';
                                }

                                // ==========================================
                                // FORM SUBMIT
                                // ==========================================
                                document.querySelector('form').addEventListener('submit', function (e) {
                                    document.querySelectorAll('input[name="questionIds"]').forEach(el => el.remove());

                                    if (selectedQuestionsMap.size === 0) {
                                        e.preventDefault();
                                        alert("Vui lòng chọn ít nhất 1 câu hỏi!");
                                        return;
                                    }

                                    for (const id of selectedQuestionsMap.keys()) {
                                        const input = document.createElement('input');
                                        input.type = 'hidden';
                                        input.name = 'questionIds';
                                        input.value = id;
                                        this.appendChild(input);
                                    }
                                });

                                // ==========================================
                                // UTILS
                                // ==========================================
                                function escapeHtml(text) {
                                    if (!text) return "";
                                    return text
                                        .replace(/&/g, "&amp;")
                                        .replace(/</g, "&lt;")
                                        .replace(/>/g, "&gt;")
                                        .replace(/"/g, "&quot;")
                                        .replace(/'/g, "&#039;");
                                }
                            </script>
                        </body>

                        </html>