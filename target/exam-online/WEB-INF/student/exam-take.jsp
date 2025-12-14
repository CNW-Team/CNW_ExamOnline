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
                        <title>Làm bài thi - ${exam.title}</title>
                        <script src="https://unpkg.com/lucide@latest"></script>
                        <style>
                            * {
                                margin: 0;
                                padding: 0;
                                box-sizing: border-box;
                            }

                            body {
                                font-family: 'Segoe UI', sans-serif;
                                background: #f5f7fa;
                                min-height: 100vh;
                            }

                            /* Header */
                            .exam-header {
                                background: white;
                                padding: 12px 24px;
                                display: flex;
                                justify-content: space-between;
                                align-items: center;
                                border-bottom: 1px solid #e5e7eb;
                                position: fixed;
                                top: 0;
                                left: 0;
                                right: 0;
                                z-index: 100;
                            }

                            .exam-title {
                                font-size: 16px;
                                font-weight: 600;
                                color: #1e3a5f;
                            }

                            .exam-subject {
                                font-size: 13px;
                                color: #64748b;
                                margin-left: 16px;
                                padding-left: 16px;
                                border-left: 1px solid #e5e7eb;
                            }

                            .header-right {
                                display: flex;
                                align-items: center;
                                gap: 16px;
                            }

                            .timer-box {
                                display: flex;
                                align-items: center;
                                gap: 8px;
                                background: white;
                                border: 2px solid #e5e7eb;
                                padding: 8px 16px;
                                border-radius: 8px;
                                font-family: 'Courier New', monospace;
                                font-size: 18px;
                                font-weight: 700;
                                color: #1e3a5f;
                            }

                            .timer-box i {
                                width: 18px;
                                height: 18px;
                            }

                            .btn-submit {
                                background: #ef4444;
                                color: white;
                                padding: 10px 20px;
                                border-radius: 8px;
                                font-weight: 600;
                                border: none;
                                cursor: pointer;
                                font-size: 14px;
                            }

                            .btn-submit:hover {
                                background: #dc2626;
                            }

                            /* Main Layout */
                            .exam-container {
                                display: flex;
                                margin-top: 60px;
                                min-height: calc(100vh - 60px);
                            }

                            /* Sidebar */
                            .sidebar {
                                width: 260px;
                                background: white;
                                border-right: 1px solid #e5e7eb;
                                padding: 20px;
                                position: fixed;
                                left: 0;
                                top: 60px;
                                bottom: 0;
                                overflow-y: auto;
                            }

                            .progress-section {
                                margin-bottom: 24px;
                            }

                            .progress-label {
                                font-size: 12px;
                                color: #64748b;
                                margin-bottom: 8px;
                                display: flex;
                                justify-content: space-between;
                            }

                            .progress-bar {
                                background: #e5e7eb;
                                height: 6px;
                                border-radius: 3px;
                                overflow: hidden;
                            }

                            .progress-fill {
                                background: linear-gradient(90deg, #22c55e 0%, #16a34a 100%);
                                height: 100%;
                                transition: width 0.3s;
                            }

                            .question-nav-title {
                                font-size: 12px;
                                color: #64748b;
                                margin-bottom: 12px;
                                font-weight: 500;
                            }

                            .question-grid {
                                display: grid;
                                grid-template-columns: repeat(5, 1fr);
                                gap: 8px;
                                margin-bottom: 20px;
                            }

                            .q-btn {
                                width: 36px;
                                height: 36px;
                                border-radius: 6px;
                                border: 2px solid #e5e7eb;
                                background: white;
                                font-size: 13px;
                                font-weight: 600;
                                cursor: pointer;
                                color: #374151;
                                transition: all 0.2s;
                            }

                            .q-btn:hover {
                                border-color: #3b82f6;
                            }

                            .q-btn.current {
                                background: #1e3a5f;
                                color: white;
                                border-color: #1e3a5f;
                            }

                            .q-btn.answered {
                                background: #22c55e;
                                color: white;
                                border-color: #22c55e;
                            }

                            .q-btn.flagged {
                                background: #f59e0b;
                                color: white;
                                border-color: #f59e0b;
                            }

                            .legend {
                                margin-top: 16px;
                                padding-top: 16px;
                                border-top: 1px solid #e5e7eb;
                            }

                            .legend-item {
                                display: flex;
                                align-items: center;
                                gap: 8px;
                                font-size: 12px;
                                color: #64748b;
                                margin-bottom: 6px;
                            }

                            .legend-dot {
                                width: 12px;
                                height: 12px;
                                border-radius: 3px;
                            }

                            .legend-dot.answered {
                                background: #22c55e;
                            }

                            .legend-dot.unanswered {
                                background: #e5e7eb;
                            }

                            .legend-dot.flagged {
                                background: #f59e0b;
                            }

                            .student-info {
                                position: absolute;
                                bottom: 20px;
                                left: 20px;
                                right: 20px;
                                padding-top: 16px;
                                border-top: 1px solid #e5e7eb;
                            }

                            .student-label {
                                font-size: 11px;
                                color: #9ca3af;
                            }

                            .student-name {
                                font-size: 14px;
                                font-weight: 600;
                                color: #1e3a5f;
                            }

                            .student-id {
                                font-size: 12px;
                                color: #64748b;
                            }

                            /* Main Content */
                            .main-content {
                                flex: 1;
                                margin-left: 260px;
                                padding: 32px 48px;
                                max-width: 900px;
                            }

                            .question-card {
                                background: white;
                                border-radius: 12px;
                                padding: 28px;
                                box-shadow: 0 1px 3px rgba(0, 0, 0, 0.08);
                            }

                            .question-header {
                                display: flex;
                                justify-content: space-between;
                                align-items: flex-start;
                                margin-bottom: 20px;
                            }

                            .question-number {
                                display: flex;
                                align-items: center;
                                gap: 12px;
                            }

                            .q-num-badge {
                                background: #1e3a5f;
                                color: white;
                                width: 36px;
                                height: 36px;
                                border-radius: 50%;
                                display: flex;
                                align-items: center;
                                justify-content: center;
                                font-weight: 700;
                                font-size: 14px;
                            }

                            .q-info {
                                font-size: 13px;
                                color: #64748b;
                            }

                            .q-info span {
                                display: block;
                            }

                            .flag-btn {
                                display: flex;
                                align-items: center;
                                gap: 6px;
                                background: none;
                                border: 1px solid #e5e7eb;
                                padding: 6px 12px;
                                border-radius: 6px;
                                font-size: 12px;
                                color: #64748b;
                                cursor: pointer;
                            }

                            .flag-btn:hover {
                                background: #f9fafb;
                            }

                            .flag-btn.flagged {
                                background: #fef3c7;
                                border-color: #f59e0b;
                                color: #b45309;
                            }

                            .question-content {
                                font-size: 16px;
                                line-height: 1.7;
                                color: #1f2937;
                                margin-bottom: 24px;
                            }

                            .answers-list {
                                display: flex;
                                flex-direction: column;
                                gap: 12px;
                            }

                            .answer-option {
                                display: flex;
                                align-items: flex-start;
                                gap: 14px;
                                padding: 16px;
                                border: 2px solid #e5e7eb;
                                border-radius: 10px;
                                cursor: pointer;
                                transition: all 0.2s;
                            }

                            .answer-option:hover {
                                background: #f9fafb;
                                border-color: #d1d5db;
                            }

                            .answer-option.selected {
                                background: #ecfdf5;
                                border-color: #22c55e;
                            }

                            .answer-option.selected .answer-letter {
                                background: #22c55e;
                                color: white;
                                border-color: #22c55e;
                            }

                            .answer-letter {
                                width: 32px;
                                height: 32px;
                                border-radius: 50%;
                                border: 2px solid #d1d5db;
                                display: flex;
                                align-items: center;
                                justify-content: center;
                                font-weight: 600;
                                font-size: 14px;
                                color: #6b7280;
                                flex-shrink: 0;
                            }

                            .answer-text {
                                flex: 1;
                                padding-top: 4px;
                                color: #374151;
                            }

                            .answer-option input {
                                display: none;
                            }

                            /* Navigation */
                            .nav-buttons {
                                display: flex;
                                justify-content: space-between;
                                margin-top: 32px;
                                padding-top: 24px;
                                border-top: 1px solid #e5e7eb;
                            }

                            .nav-btn {
                                display: flex;
                                align-items: center;
                                gap: 8px;
                                padding: 12px 20px;
                                border-radius: 8px;
                                font-size: 14px;
                                font-weight: 500;
                                cursor: pointer;
                                transition: all 0.2s;
                            }

                            .nav-btn-prev {
                                background: white;
                                border: 1px solid #e5e7eb;
                                color: #374151;
                            }

                            .nav-btn-prev:hover {
                                background: #f9fafb;
                            }

                            .nav-btn-next {
                                background: #3b82f6;
                                border: none;
                                color: white;
                            }

                            .nav-btn-next:hover {
                                background: #2563eb;
                            }

                            .nav-btn:disabled {
                                opacity: 0.5;
                                cursor: not-allowed;
                            }

                            /* Save Status */
                            .save-status {
                                position: fixed;
                                bottom: 24px;
                                right: 24px;
                                background: rgba(0, 0, 0, 0.8);
                                color: white;
                                padding: 10px 18px;
                                border-radius: 8px;
                                font-size: 13px;
                                display: none;
                                align-items: center;
                                gap: 8px;
                            }
                        </style>
                    </head>

                    <body>
                        <!-- Header -->
                        <header class="exam-header">
                            <div style="display: flex; align-items: center;">
                                <span class="exam-title">${exam.title}</span>
                                <span class="exam-subject">${exam.subjectName}</span>
                            </div>
                            <div class="header-right">
                                <div class="timer-box">
                                    <i data-lucide="clock"></i>
                                    <span id="timer">00:00</span>
                                </div>
                                <button onclick="confirmSubmit()" class="btn-submit">Nộp bài</button>
                            </div>
                        </header>

                        <div class="exam-container">
                            <!-- Sidebar -->
                            <aside class="sidebar">
                                <div class="progress-section">
                                    <div class="progress-label">
                                        <span>TIẾN ĐỘ LÀM BÀI</span>
                                        <span id="progressText">0/${fn:length(questions)}</span>
                                    </div>
                                    <div class="progress-bar">
                                        <div class="progress-fill" id="progressFill" style="width: 0%"></div>
                                    </div>
                                </div>

                                <div class="question-nav-title">DANH SÁCH CÂU HỎI</div>
                                <div class="question-grid" id="questionGrid">
                                    <c:forEach var="q" items="${questions}" varStatus="loop">
                                        <button type="button" class="q-btn" id="qbtn-${loop.index}"
                                            onclick="goToQuestion(${loop.index})">${loop.index + 1}</button>
                                    </c:forEach>
                                </div>

                                <div class="legend">
                                    <div class="legend-item">
                                        <div class="legend-dot answered"></div> Đã trả lời
                                    </div>
                                    <div class="legend-item">
                                        <div class="legend-dot unanswered"></div> Chưa trả lời
                                    </div>
                                    <div class="legend-item">
                                        <div class="legend-dot flagged"></div> Đánh dấu
                                    </div>
                                </div>

                                <div class="student-info">
                                    <div class="student-label">Sinh viên</div>
                                    <div class="student-name">${sessionScope.currentUser.fullName}</div>
                                    <div class="student-id">MSSV: ${sessionScope.currentUser.username}</div>
                                </div>
                            </aside>

                            <!-- Main Content -->
                            <main class="main-content">
                                <form id="examForm" action="${pageContext.request.contextPath}/student/exam/submit"
                                    method="post">
                                    <input type="hidden" name="resultId" value="${result.resultId}">

                                    <c:forEach var="q" items="${questions}" varStatus="loop">
                                        <div class="question-card" id="question-${loop.index}"
                                            style="display: ${loop.index == 0 ? 'block' : 'none'};">
                                            <div class="question-header">
                                                <div class="question-number">
                                                    <div class="q-num-badge">${loop.index + 1}</div>
                                                    <div class="q-info">
                                                        <span>Câu hỏi ${loop.index + 1} / ${fn:length(questions)}</span>
                                                        <span>${q.questionType == 'MULTIPLE_CHOICE' ? 'Nhiều đáp án' :
                                                            'Một đáp án'}</span>
                                                    </div>
                                                </div>
                                                <button type="button" class="flag-btn" id="flagBtn-${loop.index}"
                                                    onclick="toggleFlag(${loop.index})">
                                                    <i data-lucide="flag" style="width: 14px; height: 14px;"></i> Đánh
                                                    dấu
                                                </button>
                                            </div>

                                            <div class="question-content">${q.content}</div>

                                            <div class="answers-list">
                                                <c:set var="letters" value="A,B,C,D,E,F,G,H,I,J" />
                                                <c:set var="letterArray" value="${fn:split(letters, ',')}" />
                                                <c:forEach var="a" items="${q.answers}" varStatus="aloop">
                                                    <label class="answer-option" id="opt-${q.questionId}-${a.answerId}">
                                                        <c:choose>
                                                            <c:when test="${q.questionType == 'MULTIPLE_CHOICE'}">
                                                                <input type="checkbox" name="q-${q.questionId}"
                                                                    value="${a.answerId}"
                                                                    onchange="saveAnswer(${q.questionId}, ${loop.index})"
                                                                    ${fn:contains(savedAnswers[q.questionId],
                                                                    a.answerId) ? 'checked' : '' }>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <input type="radio" name="q-${q.questionId}"
                                                                    value="${a.answerId}"
                                                                    onchange="saveAnswer(${q.questionId}, ${loop.index})"
                                                                    ${fn:contains(savedAnswers[q.questionId],
                                                                    a.answerId) ? 'checked' : '' }>
                                                            </c:otherwise>
                                                        </c:choose>
                                                        <span class="answer-letter">${letterArray[aloop.index]}</span>
                                                        <span class="answer-text">${a.content}</span>
                                                    </label>
                                                </c:forEach>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </form>

                                <div class="nav-buttons">
                                    <button type="button" class="nav-btn nav-btn-prev" id="prevBtn"
                                        onclick="prevQuestion()">
                                        <i data-lucide="chevron-left" style="width: 18px; height: 18px;"></i> Câu trước
                                    </button>
                                    <button type="button" class="nav-btn nav-btn-next" id="nextBtn"
                                        onclick="nextQuestion()">
                                        Câu sau <i data-lucide="chevron-right" style="width: 18px; height: 18px;"></i>
                                    </button>
                                </div>
                            </main>
                        </div>

                        <div id="saveStatus" class="save-status">Đang lưu...</div>

                        <script>
                            lucide.createIcons();

                            // State
                            let currentIndex = 0;
                            const totalQuestions = ${ fn: length(questions)};
                            const answeredSet = new Set();
                            const flaggedSet = new Set();
                            let timeLeft = ${ timeLeft };

                            // Init answered questions from server
                            <c:forEach var="entry" items="${savedAnswers}">
                                <c:if test="${not empty entry.value}">
                                    <c:forEach var="q" items="${questions}" varStatus="loop">
                                        <c:if test="${entry.key == q.questionId}">
                                            answeredSet.add(${loop.index});
                                        </c:if>
                                    </c:forEach>
                                </c:if>
                            </c:forEach>

                            // Timer
                            function updateTimer() {
                                if (timeLeft <= 0) {
                                    submitExam();
                                    return;
                                }
                                timeLeft--;
                                const mins = Math.floor(timeLeft / 60);
                                const secs = timeLeft % 60;
                                document.getElementById('timer').textContent =
                                    (mins < 10 ? '0' + mins : mins) + ':' + (secs < 10 ? '0' + secs : secs);
                            }
                            setInterval(updateTimer, 1000);
                            updateTimer();

                            // Navigation
                            function showQuestion(idx) {
                                document.querySelectorAll('.question-card').forEach((el, i) => {
                                    el.style.display = i === idx ? 'block' : 'none';
                                });
                                document.querySelectorAll('.q-btn').forEach((el, i) => {
                                    el.classList.toggle('current', i === idx);
                                });
                                currentIndex = idx;
                                updateNavButtons();
                            }

                            function goToQuestion(idx) {
                                showQuestion(idx);
                            }

                            function prevQuestion() {
                                if (currentIndex > 0) showQuestion(currentIndex - 1);
                            }

                            function nextQuestion() {
                                if (currentIndex < totalQuestions - 1) showQuestion(currentIndex + 1);
                            }

                            function updateNavButtons() {
                                document.getElementById('prevBtn').disabled = currentIndex === 0;
                                document.getElementById('nextBtn').disabled = currentIndex === totalQuestions - 1;
                            }

                            // Flagging
                            function toggleFlag(idx) {
                                const btn = document.getElementById('flagBtn-' + idx);
                                const qBtn = document.getElementById('qbtn-' + idx);
                                if (flaggedSet.has(idx)) {
                                    flaggedSet.delete(idx);
                                    btn.classList.remove('flagged');
                                    qBtn.classList.remove('flagged');
                                } else {
                                    flaggedSet.add(idx);
                                    btn.classList.add('flagged');
                                    if (!answeredSet.has(idx)) {
                                        qBtn.classList.add('flagged');
                                    }
                                }
                            }

                            // Answer Selection & Save
                            function saveAnswer(questionId, qIndex) {
                                // Update UI
                                updateSelectionUI(questionId);
                                answeredSet.add(qIndex);
                                updateQuestionButton(qIndex);
                                updateProgress();

                                // Save to server
                                const statusEl = document.getElementById('saveStatus');
                                statusEl.style.display = 'flex';
                                statusEl.textContent = 'Đang lưu...';

                                const inputs = document.getElementsByName('q-' + questionId);
                                const selected = [];
                                inputs.forEach(inp => { if (inp.checked) selected.push(inp.value); });

                                const params = new URLSearchParams();
                                params.append('resultId', '${result.resultId}');
                                params.append('questionId', questionId);
                                selected.forEach(val => params.append('answerId', val));

                                fetch('${pageContext.request.contextPath}/student/exam/save-answer', {
                                    method: 'POST',
                                    body: params,
                                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
                                }).then(res => {
                                    statusEl.textContent = res.ok ? 'Đã lưu ✓' : 'Lỗi lưu!';
                                    setTimeout(() => { statusEl.style.display = 'none'; }, 1500);
                                });
                            }

                            function updateSelectionUI(questionId) {
                                const inputs = document.getElementsByName('q-' + questionId);
                                inputs.forEach(inp => {
                                    const label = inp.closest('.answer-option');
                                    label.classList.toggle('selected', inp.checked);
                                });
                            }

                            function updateQuestionButton(idx) {
                                const btn = document.getElementById('qbtn-' + idx);
                                btn.classList.remove('flagged');
                                btn.classList.add('answered');
                            }

                            function updateProgress() {
                                const count = answeredSet.size;
                                document.getElementById('progressText').textContent = count + '/' + totalQuestions;
                                document.getElementById('progressFill').style.width = (count / totalQuestions * 100) + '%';
                            }

                            // Submit
                            function confirmSubmit() {
                                const unanswered = totalQuestions - answeredSet.size;
                                let msg = 'Bạn chắc chắn muốn nộp bài?';
                                if (unanswered > 0) {
                                    msg = 'Còn ' + unanswered + ' câu chưa trả lời. Bạn chắc chắn muốn nộp bài?';
                                }
                                if (confirm(msg)) submitExam();
                            }

                            function submitExam() {
                                window.onbeforeunload = null;
                                document.getElementById('examForm').submit();
                            }

                            // Init
                            updateNavButtons();
                            updateProgress();
                            // Mark initially answered questions
                            answeredSet.forEach(idx => updateQuestionButton(idx));
                            // Init selection UI
                            document.querySelectorAll('.answer-option input:checked').forEach(inp => {
                                inp.closest('.answer-option').classList.add('selected');
                            });

                            window.onbeforeunload = function () {
                                return 'Bạn có chắc muốn thoát? Bài làm có thể chưa được nộp.';
                            };
                        </script>
                    </body>

                    </html>