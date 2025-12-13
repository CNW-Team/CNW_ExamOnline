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
    <title>${isEdit ? 'Sửa' : 'Thêm'} Câu hỏi - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        .answer-item { display: flex; align-items: flex-start; gap: 12px; padding: 12px; background: #f8f9fa; border-radius: 8px; margin-bottom: 10px; }
        .answer-item.correct { background: #d4edda; border: 1px solid #28a745; }
        .answer-item textarea { flex: 1; min-height: 60px; }
        .answer-radio, .answer-checkbox { width: 20px; height: 20px; margin-top: 20px; cursor: pointer; }
        .remove-answer { color: #dc3545; cursor: pointer; margin-top: 18px; }
        .media-preview { max-width: 200px; max-height: 150px; border-radius: 8px; margin-top: 8px; }
        .audio-preview { margin-top: 8px; }
        .question-type-card { border: 2px solid #dee2e6; border-radius: 12px; padding: 20px; cursor: pointer; transition: all 0.2s; }
        .question-type-card:hover { border-color: #007bff; }
        .question-type-card.selected { border-color: #007bff; background: #e7f3ff; }
        .question-type-card h4 { margin: 0 0 8px 0; font-size: 16px; }
        .question-type-card p { margin: 0; font-size: 13px; color: #666; }
    </style>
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
                <a href="${pageContext.request.contextPath}/admin/questions" class="nav-item active">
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
                <div class="flex items-center gap-4">
                    <a href="${pageContext.request.contextPath}/admin/questions${not empty selectedSubjectId ? '?subjectId='.concat(selectedSubjectId) : ''}" class="btn btn-ghost">
                        <i data-lucide="arrow-left"></i>
                    </a>
                    <h1 class="page-title">${isEdit ? 'Sửa' : 'Thêm'} Câu hỏi</h1>
                </div>
            </header>
            
            <div class="content-area">
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger flex items-center gap-2 mb-4">
                        <i data-lucide="alert-circle"></i> ${errorMessage}
                    </div>
                </c:if>
                
                <form action="${pageContext.request.contextPath}/admin/questions" method="post" enctype="multipart/form-data" id="questionForm">
                    <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
                    <c:if test="${isEdit}">
                        <input type="hidden" name="questionId" value="${question.questionId}">
                    </c:if>
                    
                    <div class="grid grid-cols-1 gap-6" style="max-width: 900px;">
                        
                        <!-- Step 1: Chọn môn học -->
                        <div class="card">
                            <div class="card-header">
                                <h3 class="card-title flex items-center gap-2">
                                    <span class="badge badge-primary">1</span> Chọn môn học
                                </h3>
                            </div>
                            <div class="card-body">
                                <c:choose>
                                    <c:when test="${empty subjects}">
                                        <div class="alert alert-warning">
                                            <i data-lucide="alert-triangle"></i>
                                            Chưa có môn học nào. Vui lòng <a href="${pageContext.request.contextPath}/admin/subjects?action=new" class="font-bold underline">tạo môn học</a> trước.
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <select name="subjectId" id="subjectId" class="form-select" required style="max-width: 400px;">
                                            <option value="">-- Chọn môn học --</option>
                                            <c:forEach var="s" items="${subjects}">
                                                <option value="${s.subjectId}" ${question.subjectId == s.subjectId || selectedSubjectId == s.subjectId ? 'selected' : ''}>${s.subjectCode} - ${s.subjectName}</option>
                                            </c:forEach>
                                        </select>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        
                        <!-- Step 2: Loại câu hỏi -->
                        <div class="card">
                            <div class="card-header">
                                <h3 class="card-title flex items-center gap-2">
                                    <span class="badge badge-primary">2</span> Loại câu hỏi
                                </h3>
                            </div>
                            <div class="card-body">
                                <div class="grid grid-cols-2 gap-4">
                                    <label class="question-type-card ${question.questionType == 'SINGLE' || empty question.questionType ? 'selected' : ''}" id="typeSingleCard">
                                        <input type="radio" name="questionType" value="SINGLE" class="sr-only" 
                                            ${question.questionType == 'SINGLE' || empty question.questionType ? 'checked' : ''} onchange="changeQuestionType('SINGLE')">
                                        <div class="flex items-center gap-3">
                                            <i data-lucide="circle-dot" class="text-primary"></i>
                                            <div>
                                                <h4>Single Choice</h4>
                                                <p>Chỉ có 1 đáp án đúng</p>
                                            </div>
                                        </div>
                                    </label>
                                    <label class="question-type-card ${question.questionType == 'MULTI' ? 'selected' : ''}" id="typeMultiCard">
                                        <input type="radio" name="questionType" value="MULTI" class="sr-only"
                                            ${question.questionType == 'MULTI' ? 'checked' : ''} onchange="changeQuestionType('MULTI')">
                                        <div class="flex items-center gap-3">
                                            <i data-lucide="check-square" class="text-success"></i>
                                            <div>
                                                <h4>Multiple Choice</h4>
                                                <p>Có thể có nhiều đáp án đúng</p>
                                            </div>
                                        </div>
                                    </label>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Step 3: Nội dung câu hỏi -->
                        <div class="card">
                            <div class="card-header">
                                <h3 class="card-title flex items-center gap-2">
                                    <span class="badge badge-primary">3</span> Nội dung câu hỏi
                                </h3>
                            </div>
                            <div class="card-body">
                                <div class="form-group">
                                    <label class="form-label">Nội dung câu hỏi <span class="text-danger">*</span></label>
                                    <textarea name="content" id="content" class="form-input" rows="4" required placeholder="Nhập nội dung câu hỏi...">${question.content}</textarea>
                                </div>
                                
                                <div class="grid grid-cols-2 gap-4 mt-4">
                                    <!-- Image Upload -->
                                    <div class="form-group">
                                        <label class="form-label">Hình ảnh (nếu có)</label>
                                        <input type="file" name="imageFile" id="imageFile" accept="image/*" class="form-input" onchange="previewImage(this)">
                                        <c:if test="${not empty question.mediaUrl && question.mediaType == 'IMAGE'}">
                                            <img src="${pageContext.request.contextPath}${question.mediaUrl}" class="media-preview" id="imagePreview">
                                            <input type="hidden" name="existingMediaUrl" value="${question.mediaUrl}">
                                        </c:if>
                                        <img id="imagePreviewNew" class="media-preview" style="display:none;">
                                    </div>
                                    
                                    <!-- Audio Upload -->
                                    <div class="form-group">
                                        <label class="form-label">Audio (nếu có)</label>
                                        <input type="file" name="audioFile" id="audioFile" accept="audio/*" class="form-input" onchange="previewAudio(this)">
                                        <c:if test="${not empty question.mediaUrl && question.mediaType == 'AUDIO'}">
                                            <audio controls class="audio-preview">
                                                <source src="${pageContext.request.contextPath}${question.mediaUrl}">
                                            </audio>
                                        </c:if>
                                        <audio id="audioPreviewNew" controls class="audio-preview" style="display:none;"></audio>
                                    </div>
                                </div>
                                
                                <div class="grid grid-cols-3 gap-4 mt-4">
                                    <div class="form-group">
                                        <label class="form-label">Mức độ</label>
                                        <select name="level" class="form-select">
                                            <option value="EASY" ${question.level == 'EASY' ? 'selected' : ''}>Dễ</option>
                                            <option value="MEDIUM" ${question.level == 'MEDIUM' || empty question.level ? 'selected' : ''}>Trung bình</option>
                                            <option value="HARD" ${question.level == 'HARD' ? 'selected' : ''}>Khó</option>
                                        </select>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Điểm</label>
                                        <input type="number" name="points" class="form-input" value="${not empty question.points ? question.points : 1}" min="0.5" step="0.5">
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Trạng thái</label>
                                        <select name="status" class="form-select">
                                            <option value="ACTIVE" ${question.status == 'ACTIVE' || empty question.status ? 'selected' : ''}>Active</option>
                                            <option value="INACTIVE" ${question.status == 'INACTIVE' ? 'selected' : ''}>Inactive</option>
                                        </select>
                                    </div>
                                </div>
                                
                                <div class="form-group mt-4">
                                    <label class="form-label">Tags (phân cách bởi dấu phẩy)</label>
                                    <input type="text" name="tags" class="form-input" value="${question.tags}" placeholder="VD: grammar, tense, past simple">
                                </div>
                            </div>
                        </div>
                        
                        <!-- Step 4: Đáp án -->
                        <div class="card">
                            <div class="card-header flex items-center justify-between">
                                <h3 class="card-title flex items-center gap-2">
                                    <span class="badge badge-primary">4</span> Đáp án
                                    <span class="text-sm text-muted font-normal" id="answerHint">(Chọn đáp án đúng bằng cách click vào radio button)</span>
                                </h3>
                                <button type="button" class="btn btn-sm btn-outline-primary" onclick="addAnswer()">
                                    <i data-lucide="plus"></i> Thêm đáp án
                                </button>
                            </div>
                            <div class="card-body">
                                <div id="answersContainer">
                                    <c:choose>
                                        <c:when test="${not empty question.answers}">
                                            <c:forEach var="ans" items="${question.answers}" varStatus="idx">
                                                <div class="answer-item ${ans.correct ? 'correct' : ''}" id="answer_${idx.index}">
                                                    <div class="answer-selector">
                                                        <input type="radio" name="correctAnswer" value="${idx.index}" class="answer-radio" ${ans.correct ? 'checked' : ''} onchange="markCorrect(${idx.index})">
                                                    </div>
                                                    <div class="flex-1">
                                                        <textarea name="answerContent[]" class="form-input" placeholder="Nhập đáp án ${idx.index + 1}..." required>${ans.content}</textarea>
                                                    </div>
                                                    <input type="hidden" name="answerCorrect[]" value="${ans.correct ? '1' : '0'}" id="answerCorrect_${idx.index}">
                                                    <button type="button" class="remove-answer" onclick="removeAnswer(${idx.index})" title="Xóa">
                                                        <i data-lucide="x"></i>
                                                    </button>
                                                </div>
                                            </c:forEach>
                                        </c:when>
                                        <c:otherwise>
                                            <!-- Default 4 answers -->
                                            <div class="answer-item" id="answer_0">
                                                <div class="answer-selector">
                                                    <input type="radio" name="correctAnswer" value="0" class="answer-radio" checked onchange="markCorrect(0)">
                                                </div>
                                                <div class="flex-1">
                                                    <textarea name="answerContent[]" class="form-input" placeholder="Nhập đáp án A..." required></textarea>
                                                </div>
                                                <input type="hidden" name="answerCorrect[]" value="1" id="answerCorrect_0">
                                                <button type="button" class="remove-answer" onclick="removeAnswer(0)" title="Xóa">
                                                    <i data-lucide="x"></i>
                                                </button>
                                            </div>
                                            <div class="answer-item" id="answer_1">
                                                <div class="answer-selector">
                                                    <input type="radio" name="correctAnswer" value="1" class="answer-radio" onchange="markCorrect(1)">
                                                </div>
                                                <div class="flex-1">
                                                    <textarea name="answerContent[]" class="form-input" placeholder="Nhập đáp án B..." required></textarea>
                                                </div>
                                                <input type="hidden" name="answerCorrect[]" value="0" id="answerCorrect_1">
                                                <button type="button" class="remove-answer" onclick="removeAnswer(1)" title="Xóa">
                                                    <i data-lucide="x"></i>
                                                </button>
                                            </div>
                                            <div class="answer-item" id="answer_2">
                                                <div class="answer-selector">
                                                    <input type="radio" name="correctAnswer" value="2" class="answer-radio" onchange="markCorrect(2)">
                                                </div>
                                                <div class="flex-1">
                                                    <textarea name="answerContent[]" class="form-input" placeholder="Nhập đáp án C..." required></textarea>
                                                </div>
                                                <input type="hidden" name="answerCorrect[]" value="0" id="answerCorrect_2">
                                                <button type="button" class="remove-answer" onclick="removeAnswer(2)" title="Xóa">
                                                    <i data-lucide="x"></i>
                                                </button>
                                            </div>
                                            <div class="answer-item" id="answer_3">
                                                <div class="answer-selector">
                                                    <input type="radio" name="correctAnswer" value="3" class="answer-radio" onchange="markCorrect(3)">
                                                </div>
                                                <div class="flex-1">
                                                    <textarea name="answerContent[]" class="form-input" placeholder="Nhập đáp án D..." required></textarea>
                                                </div>
                                                <input type="hidden" name="answerCorrect[]" value="0" id="answerCorrect_3">
                                                <button type="button" class="remove-answer" onclick="removeAnswer(3)" title="Xóa">
                                                    <i data-lucide="x"></i>
                                                </button>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Step 5: Giải thích -->
                        <div class="card">
                            <div class="card-header">
                                <h3 class="card-title flex items-center gap-2">
                                    <span class="badge badge-neutral">Tùy chọn</span> Giải thích đáp án
                                </h3>
                            </div>
                            <div class="card-body">
                                <textarea name="explanation" class="form-input" rows="3" placeholder="Giải thích tại sao đáp án đó đúng...">${question.explanation}</textarea>
                            </div>
                        </div>
                        
                        <div class="flex items-center gap-3">
                            <button type="submit" class="btn btn-primary">
                                <i data-lucide="save"></i> ${isEdit ? 'Cập nhật' : 'Lưu câu hỏi'}
                            </button>
                            <button type="button" class="btn btn-success" onclick="saveAndAddMore()">
                                <i data-lucide="plus"></i> Lưu & Thêm câu mới
                            </button>
                            <a href="${pageContext.request.contextPath}/admin/questions" class="btn btn-ghost">Hủy</a>
                        </div>
                    </div>
                </form>
            </div>
        </main>
    </div>
    
    <script>
        lucide.createIcons();
        
        let answerCount = document.querySelectorAll('.answer-item').length;
        let questionType = '${question.questionType == "MULTI" ? "MULTI" : "SINGLE"}';
        
        function changeQuestionType(type) {
            questionType = type;
            document.getElementById('typeSingleCard').classList.toggle('selected', type === 'SINGLE');
            document.getElementById('typeMultiCard').classList.toggle('selected', type === 'MULTI');
            
            const hint = document.getElementById('answerHint');
            const selectors = document.querySelectorAll('.answer-selector');
            
            if (type === 'SINGLE') {
                hint.textContent = '(Chọn đáp án đúng bằng cách click vào radio button)';
                selectors.forEach((sel, idx) => {
                    sel.innerHTML = `<input type="radio" name="correctAnswer" value="${idx}" class="answer-radio" onchange="markCorrect(${idx})">`;
                });
            } else {
                hint.textContent = '(Chọn các đáp án đúng bằng checkbox)';
                selectors.forEach((sel, idx) => {
                    const isChecked = document.getElementById('answerCorrect_' + idx)?.value === '1';
                    sel.innerHTML = `<input type="checkbox" name="correctAnswers" value="${idx}" class="answer-checkbox" ${isChecked ? 'checked' : ''} onchange="markCorrectMulti(${idx})">`;
                });
            }
            lucide.createIcons();
        }
        
        function markCorrect(idx) {
            document.querySelectorAll('.answer-item').forEach((item, i) => {
                item.classList.remove('correct');
                const hidden = document.getElementById('answerCorrect_' + i);
                if (hidden) hidden.value = '0';
            });
            document.getElementById('answer_' + idx).classList.add('correct');
            document.getElementById('answerCorrect_' + idx).value = '1';
        }
        
        function markCorrectMulti(idx) {
            const checkbox = document.querySelector(`input[name="correctAnswers"][value="${idx}"]`);
            const item = document.getElementById('answer_' + idx);
            const hidden = document.getElementById('answerCorrect_' + idx);
            
            if (checkbox.checked) {
                item.classList.add('correct');
                hidden.value = '1';
            } else {
                item.classList.remove('correct');
                hidden.value = '0';
            }
        }
        
        function addAnswer() {
            const container = document.getElementById('answersContainer');
            const idx = answerCount++;
            const selector = questionType === 'SINGLE' 
                ? `<input type="radio" name="correctAnswer" value="${idx}" class="answer-radio" onchange="markCorrect(${idx})">`
                : `<input type="checkbox" name="correctAnswers" value="${idx}" class="answer-checkbox" onchange="markCorrectMulti(${idx})">`;
            
            const div = document.createElement('div');
            div.className = 'answer-item';
            div.id = 'answer_' + idx;
            div.innerHTML = `
                <div class="answer-selector">${selector}</div>
                <div class="flex-1">
                    <textarea name="answerContent[]" class="form-input" placeholder="Nhập đáp án mới..." required></textarea>
                </div>
                <input type="hidden" name="answerCorrect[]" value="0" id="answerCorrect_${idx}">
                <button type="button" class="remove-answer" onclick="removeAnswer(${idx})" title="Xóa">
                    <i data-lucide="x"></i>
                </button>
            `;
            container.appendChild(div);
            lucide.createIcons();
        }
        
        function removeAnswer(idx) {
            const items = document.querySelectorAll('.answer-item');
            if (items.length <= 2) {
                alert('Phải có ít nhất 2 đáp án!');
                return;
            }
            document.getElementById('answer_' + idx)?.remove();
        }
        
        function previewImage(input) {
            if (input.files && input.files[0]) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    const preview = document.getElementById('imagePreviewNew');
                    preview.src = e.target.result;
                    preview.style.display = 'block';
                };
                reader.readAsDataURL(input.files[0]);
            }
        }
        
        function previewAudio(input) {
            if (input.files && input.files[0]) {
                const audio = document.getElementById('audioPreviewNew');
                audio.src = URL.createObjectURL(input.files[0]);
                audio.style.display = 'block';
            }
        }
        
        function saveAndAddMore() {
            const form = document.getElementById('questionForm');
            const input = document.createElement('input');
            input.type = 'hidden';
            input.name = 'addMore';
            input.value = 'true';
            form.appendChild(input);
            form.submit();
        }
        
        // Init question type on page load
        document.addEventListener('DOMContentLoaded', function() {
            changeQuestionType(questionType);
        });
    </script>
</body>
</html>
