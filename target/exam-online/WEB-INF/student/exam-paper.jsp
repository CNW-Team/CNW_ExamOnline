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
    <title>Làm bài thi - ${exam.title}</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        body { background: #f5f7fa; min-height: 100vh; padding-top: 80px; font-family: 'Segoe UI', sans-serif; }
        
        .exam-header { position: fixed; top: 0; left: 0; right: 0; background: white; height: 70px; display: flex; align-items: center; justify-content: space-between; padding: 0 40px; box-shadow: 0 2px 10px rgba(0,0,0,0.05); z-index: 100; }
        .exam-status { display: flex; align-items: center; gap: 20px; }
        .timer-box { font-family: monospace; font-size: 24px; font-weight: 700; color: #1e3a5f; background: #e0f2fe; padding: 8px 16px; border-radius: 8px; border: 2px solid #0284c7; }
        .btn-submit { background: #16a34a; color: white; padding: 10px 24px; border-radius: 8px; font-weight: 600; text-decoration: none; border: none; cursor: pointer; transition: all 0.2s; }
        .btn-submit:hover { background: #15803d; }
        
        .exam-container { max-width: 900px; margin: 0 auto; padding-bottom: 60px; }
        .question-card { background: white; border-radius: 12px; padding: 24px; margin-bottom: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
        .question-header { display: flex; justify-content: space-between; margin-bottom: 16px; border-bottom: 1px solid #e2e8f0; padding-bottom: 12px; }
        .q-number { font-weight: 700; color: #1e3a5f; }
        .q-points { font-size: 13px; color: #64748b; background: #f1f5f9; padding: 2px 8px; border-radius: 4px; }
        .q-content { font-size: 16px; margin-bottom: 20px; line-height: 1.6; }
        
        .answers-grid { display: grid; gap: 12px; }
        .answer-label { display: flex; cursor: pointer; border: 2px solid #e2e8f0; border-radius: 8px; padding: 16px; transition: all 0.2s; align-items: flex-start; gap: 12px; position: relative; }
        .answer-label:hover { background: #f8fafc; border-color: #cbd5e1; }
        .answer-label input { margin-top: 4px; }
        .answer-label.selected { background: #ecfdf5; border-color: #10b981; }
        .answer-content { flex: 1; }
        
        .saving-status { position: fixed; bottom: 20px; right: 20px; background: rgba(0,0,0,0.8); color: white; padding: 8px 16px; border-radius: 20px; font-size: 12px; display: none; }
    </style>
</head>
<body>
    <header class="exam-header">
        <div>
            <h1 class="text-xl font-bold text-gray-800">${exam.title}</h1>
            <span class="text-sm text-gray-500">Môn: ${exam.subjectName}</span>
        </div>
        <div class="exam-status">
            <div id="timer" class="timer-box">00:00:00</div>
            <button onclick="confirmSubmit()" class="btn-submit">
                Nộp bài
            </button>
        </div>
    </header>

    <div class="exam-container">
        <form id="examForm" action="${pageContext.request.contextPath}/student/exam/submit" method="post">
            <input type="hidden" name="resultId" value="${result.resultId}">
            
            <c:forEach var="q" items="${questions}" varStatus="loop">
                <div class="question-card" id="q-${q.questionId}">
                    <div class="question-header">
                        <span class="q-number">Câu hỏi ${loop.index + 1}</span>
                        <span class="q-points">${q.points} điểm</span>
                    </div>
                    
                    <div class="q-content">
                        ${q.content}
                    </div>
                    
                    <div class="answers-grid">
                        <c:forEach var="a" items="${q.answers}" varStatus="aloop">
                            <label class="answer-label" id="label-${a.answerId}">
                                <c:choose>
                                    <c:when test="${q.questionType == 'MULTIPLE_CHOICE'}">
                                        <input type="checkbox" name="q-${q.questionId}" value="${a.answerId}" 
                                               onchange="saveAnswer('${q.questionId}')"
                                               ${fn:contains(savedAnswers[q.questionId], a.answerId) ? 'checked' : ''}>
                                    </c:when>
                                    <c:otherwise>
                                        <input type="radio" name="q-${q.questionId}" value="${a.answerId}" 
                                               onchange="saveAnswer('${q.questionId}')"
                                               ${fn:contains(savedAnswers[q.questionId], a.answerId) ? 'checked' : ''}>
                                    </c:otherwise>
                                </c:choose>
                                
                                <%-- Dùng mã HTML entity để hiển thị A, B, C... --%>
                                <span class="font-bold mr-2">&#${65 + aloop.index};.</span>
                                
                                <span class="answer-content">${a.content}</span>
                            </label>
                        </c:forEach>
                    </div>
                </div>
            </c:forEach>
        </form>
    </div>
    
    <div id="saveStatus" class="saving-status">
        <i data-lucide="save"></i> Đang lưu...
    </div>

    <script>
        lucide.createIcons();
        
        // Timer Logic
        // Fix lỗi: Dùng var và parseInt để tránh lỗi cú pháp đỏ trong IDE
        var timeLeft = parseInt('${timeLeft}'); 
        const timerEl = document.getElementById('timer');
        
        function updateTimer() {
            if (timeLeft <= 0) {
                if(!window.isSubmitted) {
                    window.isSubmitted = true;
                    submitExam();
                }
                return;
            }
            timeLeft--;
            const hours = Math.floor(timeLeft / 3600);
            const minutes = Math.floor((timeLeft % 3600) / 60);
            const seconds = timeLeft % 60;
            timerEl.textContent = 
                (hours < 10 ? "0" + hours : hours) + ":" + 
                (minutes < 10 ? "0" + minutes : minutes) + ":" + 
                (seconds < 10 ? "0" + seconds : seconds);
        }
        setInterval(updateTimer, 1000);
        updateTimer();
        
        // Auto Save Logic
        function saveAnswer(questionId) {
            updateSelectionStyles(questionId);
            
            const statusEl = document.getElementById('saveStatus');
            statusEl.style.display = 'block';
            statusEl.textContent = 'Đang lưu...';
            statusEl.style.background = 'rgba(0,0,0,0.8)';
            
            // Collect selected value(s)
            const inputs = document.getElementsByName('q-' + questionId);
            const selected = [];
            for (let i = 0; i < inputs.length; i++) {
                if (inputs[i].checked) {
                    selected.push(inputs[i].value);
                }
            }
            
            // Prepare FormData
            const params = new URLSearchParams();
            params.append('resultId', '${result.resultId}');
            params.append('questionId', questionId);
            for (let val of selected) {
                params.append('answerId', val);
            }
            
            // Send AJAX
            fetch('${pageContext.request.contextPath}/student/exam/save-answer', {
                method: 'POST',
                body: params,
                headers: {
                   'Content-Type': 'application/x-www-form-urlencoded',
                }
            }).then(response => {
                if (response.ok) {
                    statusEl.textContent = 'Đã lưu';
                    setTimeout(() => { statusEl.style.display = 'none'; }, 1000);
                } else {
                    statusEl.textContent = 'Lỗi lưu bài!';
                    statusEl.style.background = 'red';
                }
            }).catch(err => {
                console.error(err);
                statusEl.textContent = 'Lỗi mạng!';
                statusEl.style.background = 'red';
            });
        }
        
        function updateSelectionStyles(questionId) {
            const inputs = document.getElementsByName('q-' + questionId);
            for (let i = 0; i < inputs.length; i++) {
                const label = inputs[i].closest('label');
                if (inputs[i].checked) {
                    label.classList.add('selected');
                } else {
                    label.classList.remove('selected');
                }
            }
        }
        
        // Init styles
        document.querySelectorAll('input[type=radio]:checked, input[type=checkbox]:checked').forEach(el => {
            el.closest('label').classList.add('selected');
        });
        
        function confirmSubmit() {
            if (confirm('Bạn chắc chắn muốn nộp bài? Hành động này không thể hoàn tác.')) {
                submitExam();
            }
        }
        
        function submitExam() {
            window.isSubmitted = true;
            window.onbeforeunload = null;
            document.getElementById('examForm').submit();
        }
        
        window.onbeforeunload = function() {
            if (!window.isSubmitted) {
                return "Bạn có chắc muốn thoát? Bài làm có thể chưa được nộp.";
            }
        };
    </script>
</body>
</html>