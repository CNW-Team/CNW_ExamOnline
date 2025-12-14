<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ page isELIgnored="false" %>
<% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath() + "/index.jsp"); return; } %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${isEdit ? 'Sửa' : 'Thêm'} câu hỏi - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        .answer-row { display: flex; align-items: center; gap: 10px; margin-bottom: 10px; padding: 12px; background: #f8f9fa; border-radius: 8px; border: 2px solid transparent; }
        .answer-row.correct { background: #d1fae5; border-color: #10b981; }
    </style>
</head>
<body class="bg-neutral-light">
    <div class="admin-layout">
        <jsp:include page="/admin/includes/sidebar.jsp" />
        
        <main class="main-content">
            <header class="top-header">
                <div class="flex items-center gap-4">
                    <a href="${pageContext.request.contextPath}/admin/questions<c:if test='${not empty selectedSubjectId}'>?subjectId=${selectedSubjectId}</c:if>" class="btn btn-ghost">
                        <i data-lucide="arrow-left"></i>
                    </a>
                    <h1 class="page-title">${isEdit ? 'Sửa câu hỏi' : 'Thêm câu hỏi mới'}</h1>
                </div>
            </header>

            <div class="content-area" style="max-width: 800px;">
                <c:if test="${not empty sessionScope.errorMessage}">
                    <div class="alert alert-danger mb-4">${sessionScope.errorMessage}</div>
                    <c:remove var="errorMessage" scope="session"/>
                </c:if>

                <form id="questionForm" action="${pageContext.request.contextPath}/admin/questions" method="post">
                    <input type="hidden" name="action" value="${isEdit ? 'update' : 'create'}">
                    <c:if test="${isEdit}">
                        <input type="hidden" name="questionId" value="${question.questionId}">
                    </c:if>

                    <!-- Môn học -->
                    <div class="card mb-4">
                        <div class="card-header"><h3 class="card-title">Môn học</h3></div>
                        <div class="card-body">
                            <c:choose>
                                <c:when test="${not empty selectedSubjectId}">
                                    <input type="hidden" name="subjectId" value="${selectedSubjectId}">
                                    <c:forEach var="s" items="${subjects}">
                                        <c:if test="${s.subjectId == selectedSubjectId}">
                                            <div class="p-3 bg-blue-50 border border-blue-200 rounded-lg">
                                                <strong class="text-blue-800">${s.subjectName}</strong>
                                                <span class="text-blue-600 ml-2">(${s.subjectCode})</span>
                                            </div>
                                        </c:if>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <select name="subjectId" class="form-select" required>
                                        <option value="">-- Chọn môn học --</option>
                                        <c:forEach var="s" items="${subjects}">
                                            <option value="${s.subjectId}" ${question.subjectId == s.subjectId ? 'selected' : ''}>${s.subjectCode} - ${s.subjectName}</option>
                                        </c:forEach>
                                    </select>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <!-- Loại câu hỏi -->
                    <div class="card mb-4">
                        <div class="card-header"><h3 class="card-title">Loại câu hỏi</h3></div>
                        <div class="card-body">
                            <div class="flex gap-4">
                                <label class="flex items-center gap-2 p-3 border rounded-lg cursor-pointer hover:bg-gray-50">
                                    <input type="radio" name="questionType" value="SINGLE" ${empty question.questionType || question.questionType == 'SINGLE' ? 'checked' : ''} onchange="updateAnswerMode()">
                                    <span>Một đáp án đúng</span>
                                </label>
                                <label class="flex items-center gap-2 p-3 border rounded-lg cursor-pointer hover:bg-gray-50">
                                    <input type="radio" name="questionType" value="MULTI" ${question.questionType == 'MULTI' ? 'checked' : ''} onchange="updateAnswerMode()">
                                    <span>Nhiều đáp án đúng</span>
                                </label>
                            </div>
                        </div>
                    </div>

                    <!-- Nội dung câu hỏi -->
                    <div class="card mb-4">
                        <div class="card-header"><h3 class="card-title">Nội dung câu hỏi <span class="text-danger">*</span></h3></div>
                        <div class="card-body">
                            <textarea name="content" rows="4" class="form-textarea w-full" required placeholder="Nhập nội dung câu hỏi...">${question.content}</textarea>
                            <div class="grid grid-cols-2 gap-4 mt-4">
                                <div>
                                    <label class="form-label">Độ khó</label>
                                    <select name="level" class="form-select">
                                        <option value="EASY" ${question.level == 'EASY' ? 'selected' : ''}>Dễ</option>
                                        <option value="MEDIUM" ${empty question.level || question.level == 'MEDIUM' ? 'selected' : ''}>Trung bình</option>
                                        <option value="HARD" ${question.level == 'HARD' ? 'selected' : ''}>Khó</option>
                                    </select>
                                </div>
                                <div>
                                    <label class="form-label">Điểm</label>
                                    <input type="number" name="points" step="0.5" min="0.5" max="10" value="${not empty question.points ? question.points : '1.0'}" class="form-input">
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Đáp án -->
                    <div class="card mb-4">
                        <div class="card-header flex justify-between items-center">
                            <h3 class="card-title">Đáp án <span class="text-sm text-muted font-normal">(Click vào để chọn đáp án đúng)</span></h3>
                            <button type="button" onclick="addAnswer()" class="btn btn-sm btn-outline-primary">+ Thêm đáp án</button>
                        </div>
                        <div class="card-body">
                            <div id="answersContainer">
                                <c:choose>
                                    <c:when test="${not empty question.answers}">
                                        <c:set var="letters" value="A,B,C,D,E,F,G,H,I,J"/>
                                        <c:forEach var="ans" items="${question.answers}" varStatus="idx">
                                            <c:set var="letterArray" value="${fn:split(letters, ',')}"/>
                                            <div class="answer-row ${ans.correct ? 'correct' : ''}" onclick="selectAnswer(this)">
                                                <input type="hidden" name="isCorrect_${idx.index}" value="${ans.correct ? '1' : '0'}">
                                                <span class="answer-label font-bold text-gray-500 w-6">${letterArray[idx.index]}.</span>
                                                <input type="text" name="answerContent_${idx.index}" value="${fn:escapeXml(ans.content)}" class="form-input flex-1" placeholder="Nhập đáp án..." required onclick="event.stopPropagation()">
                                                <button type="button" onclick="event.stopPropagation(); removeAnswer(this)" class="btn btn-sm btn-ghost text-danger">Xóa</button>
                                            </div>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="answer-row" onclick="selectAnswer(this)">
                                            <input type="hidden" name="isCorrect_0" value="0">
                                            <span class="answer-label font-bold text-gray-500 w-6">A.</span>
                                            <input type="text" name="answerContent_0" class="form-input flex-1" placeholder="Đáp án A" required onclick="event.stopPropagation()">
                                            <button type="button" onclick="event.stopPropagation(); removeAnswer(this)" class="btn btn-sm btn-ghost text-danger">Xóa</button>
                                        </div>
                                        <div class="answer-row" onclick="selectAnswer(this)">
                                            <input type="hidden" name="isCorrect_1" value="0">
                                            <span class="answer-label font-bold text-gray-500 w-6">B.</span>
                                            <input type="text" name="answerContent_1" class="form-input flex-1" placeholder="Đáp án B" required onclick="event.stopPropagation()">
                                            <button type="button" onclick="event.stopPropagation(); removeAnswer(this)" class="btn btn-sm btn-ghost text-danger">Xóa</button>
                                        </div>
                                        <div class="answer-row" onclick="selectAnswer(this)">
                                            <input type="hidden" name="isCorrect_2" value="0">
                                            <span class="answer-label font-bold text-gray-500 w-6">C.</span>
                                            <input type="text" name="answerContent_2" class="form-input flex-1" placeholder="Đáp án C" required onclick="event.stopPropagation()">
                                            <button type="button" onclick="event.stopPropagation(); removeAnswer(this)" class="btn btn-sm btn-ghost text-danger">Xóa</button>
                                        </div>
                                        <div class="answer-row" onclick="selectAnswer(this)">
                                            <input type="hidden" name="isCorrect_3" value="0">
                                            <span class="answer-label font-bold text-gray-500 w-6">D.</span>
                                            <input type="text" name="answerContent_3" class="form-input flex-1" placeholder="Đáp án D" required onclick="event.stopPropagation()">
                                            <button type="button" onclick="event.stopPropagation(); removeAnswer(this)" class="btn btn-sm btn-ghost text-danger">Xóa</button>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <input type="hidden" name="answerCount" id="answerCount" value="4">
                        </div>
                    </div>

                    <!-- Giải thích -->
                    <div class="card mb-4">
                        <div class="card-header"><h3 class="card-title">Giải thích (tùy chọn)</h3></div>
                        <div class="card-body">
                            <textarea name="explanation" rows="2" class="form-textarea w-full" placeholder="Giải thích đáp án đúng...">${question.explanation}</textarea>
                        </div>
                    </div>

                    <!-- Submit -->
                    <div class="flex gap-3 justify-end">
                        <a href="${pageContext.request.contextPath}/admin/questions<c:if test='${not empty selectedSubjectId}'>?subjectId=${selectedSubjectId}</c:if>" class="btn btn-outline-neutral">Hủy</a>
                        <button type="submit" class="btn btn-primary">${isEdit ? 'Cập nhật' : 'Lưu câu hỏi'}</button>
                        <c:if test="${!isEdit}">
                            <button type="button" onclick="saveAndAddMore()" class="btn btn-success">Lưu & Thêm tiếp</button>
                        </c:if>
                    </div>
                </form>
            </div>
        </main>
    </div>

    <script>
        lucide.createIcons();
        let answerIndex = document.querySelectorAll('.answer-row').length;

        function isSingleChoice() {
            return document.querySelector('input[name="questionType"]:checked').value === 'SINGLE';
        }

        function selectAnswer(row) {
            const hiddenInput = row.querySelector('input[type="hidden"]');
            
            if (isSingleChoice()) {
                // Single choice: deselect all others first
                document.querySelectorAll('.answer-row').forEach(r => {
                    r.classList.remove('correct');
                    r.querySelector('input[type="hidden"]').value = '0';
                });
                row.classList.add('correct');
                hiddenInput.value = '1';
            } else {
                // Multi choice: toggle this one
                if (row.classList.contains('correct')) {
                    row.classList.remove('correct');
                    hiddenInput.value = '0';
                } else {
                    row.classList.add('correct');
                    hiddenInput.value = '1';
                }
            }
        }

        function updateAnswerMode() {
            // If switching to SINGLE and multiple are selected, keep only the first
            if (isSingleChoice()) {
                const correctRows = document.querySelectorAll('.answer-row.correct');
                if (correctRows.length > 1) {
                    for (let i = 1; i < correctRows.length; i++) {
                        correctRows[i].classList.remove('correct');
                        correctRows[i].querySelector('input[type="hidden"]').value = '0';
                    }
                }
            }
        }

        function addAnswer() {
            const container = document.getElementById('answersContainer');
            const letter = String.fromCharCode(65 + answerIndex);
            const div = document.createElement('div');
            div.className = 'answer-row';
            div.onclick = function() { selectAnswer(this); };
            div.innerHTML = '<input type="hidden" name="isCorrect_' + answerIndex + '" value="0">' +
                '<span class="answer-label font-bold text-gray-500 w-6">' + letter + '.</span>' +
                '<input type="text" name="answerContent_' + answerIndex + '" class="form-input flex-1" placeholder="Đáp án ' + letter + '" required onclick="event.stopPropagation()">' +
                '<button type="button" onclick="event.stopPropagation(); removeAnswer(this)" class="btn btn-sm btn-ghost text-danger">Xóa</button>';
            container.appendChild(div);
            answerIndex++;
            document.getElementById('answerCount').value = answerIndex;
        }

        function removeAnswer(btn) {
            const container = document.getElementById('answersContainer');
            if (container.children.length > 2) {
                btn.closest('.answer-row').remove();
                // Re-label answers
                const rows = container.querySelectorAll('.answer-row');
                rows.forEach((row, i) => {
                    row.querySelector('.answer-label').textContent = String.fromCharCode(65 + i) + '.';
                });
            } else {
                alert('Cần ít nhất 2 đáp án!');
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
    </script>
</body>
</html>
