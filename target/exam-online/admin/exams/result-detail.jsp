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
                            <title>Chi tiết kết quả - ${exam.title}</title>
                            <script src="https://unpkg.com/lucide@latest"></script>
                            <style>
                                * {
                                    margin: 0;
                                    padding: 0;
                                    box-sizing: border-box;
                                }

                                body {
                                    font-family: 'Segoe UI', sans-serif;
                                    background: #f1f5f9;
                                    color: #1e293b;
                                }

                                .container {
                                    max-width: 1000px;
                                    margin: 30px auto;
                                    padding: 0 20px;
                                }

                                .header-card {
                                    background: white;
                                    border-radius: 12px;
                                    padding: 24px;
                                    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
                                    margin-bottom: 24px;
                                    display: flex;
                                    justify-content: space-between;
                                    align-items: center;
                                }

                                .header-title h1 {
                                    font-size: 20px;
                                    font-weight: 700;
                                    color: #0f172a;
                                    margin-bottom: 8px;
                                }

                                .header-subtitle {
                                    font-size: 14px;
                                    color: #64748b;
                                }

                                .close-btn {
                                    display: inline-flex;
                                    align-items: center;
                                    gap: 8px;
                                    padding: 8px 16px;
                                    background: #e2e8f0;
                                    color: #475569;
                                    border-radius: 6px;
                                    text-decoration: none;
                                    font-weight: 500;
                                    transition: all 0.2s;
                                }

                                .close-btn:hover {
                                    background: #cbd5e1;
                                }

                                .stats-grid {
                                    display: grid;
                                    grid-template-columns: repeat(4, 1fr);
                                    gap: 16px;
                                    margin-bottom: 24px;
                                }

                                .stat-card {
                                    background: white;
                                    padding: 20px;
                                    border-radius: 12px;
                                    box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
                                }

                                .stat-value {
                                    font-size: 24px;
                                    font-weight: 700;
                                    color: #0f172a;
                                    margin-bottom: 4px;
                                }

                                .stat-label {
                                    font-size: 13px;
                                    color: #64748b;
                                    font-weight: 500;
                                }

                                .stat-value.pass {
                                    color: #16a34a;
                                }

                                .stat-value.fail {
                                    color: #dc2626;
                                }

                                .questions-card {
                                    background: white;
                                    border-radius: 12px;
                                    overflow: hidden;
                                    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
                                }

                                .card-header {
                                    padding: 16px 24px;
                                    border-bottom: 1px solid #e2e8f0;
                                    font-weight: 600;
                                    font-size: 16px;
                                }

                                .q-table {
                                    width: 100%;
                                    border-collapse: collapse;
                                }

                                .q-table th {
                                    background: #f8fafc;
                                    text-align: left;
                                    padding: 12px 24px;
                                    font-size: 13px;
                                    color: #64748b;
                                    font-weight: 600;
                                    border-bottom: 1px solid #e2e8f0;
                                }

                                .q-table td {
                                    padding: 16px 24px;
                                    border-bottom: 1px solid #f1f5f9;
                                    font-size: 14px;
                                }

                                .q-table tr:last-child td {
                                    border-bottom: none;
                                }

                                .q-table tr:hover {
                                    background: #f8fafc;
                                }

                                .status-badge {
                                    display: inline-flex;
                                    align-items: center;
                                    gap: 6px;
                                    padding: 4px 10px;
                                    border-radius: 20px;
                                    font-size: 12px;
                                    font-weight: 600;
                                }

                                .status-badge.correct {
                                    background: #dcfce7;
                                    color: #166534;
                                }

                                .status-badge.wrong {
                                    background: #fee2e2;
                                    color: #991b1b;
                                }

                                .status-badge.skipped {
                                    background: #f1f5f9;
                                    color: #64748b;
                                }

                                .view-btn {
                                    background: #eff6ff;
                                    color: #2563eb;
                                    border: none;
                                    width: 32px;
                                    height: 32px;
                                    border-radius: 6px;
                                    display: inline-flex;
                                    align-items: center;
                                    justify-content: center;
                                    cursor: pointer;
                                    transition: all 0.2s;
                                }

                                .view-btn:hover {
                                    background: #dbeafe;
                                }

                                /* Modal */
                                .modal-overlay {
                                    position: fixed;
                                    top: 0;
                                    left: 0;
                                    right: 0;
                                    bottom: 0;
                                    background: rgba(0, 0, 0, 0.5);
                                    display: none;
                                    align-items: center;
                                    justify-content: center;
                                    z-index: 1000;
                                    opacity: 0;
                                    transition: opacity 0.2s;
                                }

                                .modal-overlay.active {
                                    display: flex;
                                    opacity: 1;
                                }

                                .modal-content {
                                    background: white;
                                    width: 100%;
                                    max-width: 700px;
                                    border-radius: 16px;
                                    max-height: 90vh;
                                    display: flex;
                                    flex-direction: column;
                                    box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
                                    transform: scale(0.95);
                                    transition: transform 0.2s;
                                }

                                .modal-overlay.active .modal-content {
                                    transform: scale(1);
                                }

                                .modal-header {
                                    padding: 20px 24px;
                                    border-bottom: 1px solid #e2e8f0;
                                    display: flex;
                                    justify-content: space-between;
                                    align-items: center;
                                }

                                .modal-title {
                                    font-size: 18px;
                                    font-weight: 700;
                                    color: #0f172a;
                                    display: flex;
                                    align-items: center;
                                    gap: 12px;
                                }

                                .modal-close {
                                    background: none;
                                    border: none;
                                    cursor: pointer;
                                    color: #64748b;
                                }

                                .modal-close:hover {
                                    color: #0f172a;
                                }

                                .modal-body {
                                    padding: 24px;
                                    overflow-y: auto;
                                    font-size: 16px;
                                    line-height: 1.6;
                                }

                                .q-text {
                                    font-weight: 500;
                                    margin-bottom: 20px;
                                    color: #1e293b;
                                }

                                .option-list {
                                    display: flex;
                                    flex-direction: column;
                                    gap: 12px;
                                }

                                .option-item {
                                    display: flex;
                                    align-items: flex-start;
                                    gap: 12px;
                                    padding: 12px 16px;
                                    border: 2px solid #e2e8f0;
                                    border-radius: 10px;
                                }

                                .option-item.correct {
                                    border-color: #22c55e;
                                    background: #f0fdf4;
                                }

                                .option-item.user-wrong {
                                    border-color: #ef4444;
                                    background: #fef2f2;
                                }

                                .option-item.user-correct {
                                    border-color: #22c55e;
                                    background: #dcfce7;
                                }

                                .opt-letter {
                                    width: 28px;
                                    height: 28px;
                                    border-radius: 50%;
                                    background: #f1f5f9;
                                    color: #64748b;
                                    display: flex;
                                    align-items: center;
                                    justify-content: center;
                                    font-weight: 600;
                                    font-size: 13px;
                                    flex-shrink: 0;
                                }

                                .option-item.correct .opt-letter {
                                    background: #22c55e;
                                    color: white;
                                }

                                .option-item.user-wrong .opt-letter {
                                    background: #ef4444;
                                    color: white;
                                }

                                .option-item.user-correct .opt-letter {
                                    background: #16a34a;
                                    color: white;
                                }

                                .opt-content {
                                    flex: 1;
                                    font-size: 14px;
                                }

                                .status-msg {
                                    margin-top: 8px;
                                    font-size: 12px;
                                    font-weight: 600;
                                }

                                .text-correct {
                                    color: #16a34a;
                                }

                                .text-wrong {
                                    color: #dc2626;
                                }
                            </style>
                        </head>

                        <body>

                            <div class="container">
                                <div class="header-card">
                                    <div class="header-title">
                                        <h1>${result.studentName}</h1>
                                        <div class="header-subtitle">Bài thi: ${exam.title}</div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/exams?action=results&id=${exam.examId}"
                                        class="close-btn">
                                        <i data-lucide="arrow-left" style="width: 16px; height: 16px;"></i> Quay lại
                                    </a>
                                </div>

                                <!-- Stats -->
                                <div class="stats-grid">
                                    <div class="stat-card">
                                        <div class="stat-value ${result.passed ? 'pass' : 'fail'}">
                                            <fmt:formatNumber value="${result.score}" maxFractionDigits="2" />
                                            <span style="font-size: 16px; color: #94a3b8; font-weight: 500;">/
                                                ${exam.totalPoints}</span>
                                        </div>
                                        <div class="stat-label">Điểm số</div>
                                    </div>
                                    <div class="stat-card">
                                        <div class="stat-value ${result.passed ? 'pass' : 'fail'}">
                                            ${result.passed ? 'ĐẠT' : 'KHÔNG ĐẠT'}
                                        </div>
                                        <div class="stat-label">Trạng thái</div>
                                    </div>
                                    <div class="stat-card">
                                        <div class="stat-value text-slate-800">
                                            ${fn:length(questions)}
                                        </div>
                                        <div class="stat-label">Tổng số câu hỏi</div>
                                    </div>
                                    <div class="stat-card">
                                        <div class="stat-value text-slate-800">
                                            <fmt:formatDate value="${result.submitTime}" pattern="HH:mm dd/MM" />
                                        </div>
                                        <div class="stat-label">Thời gian nộp</div>
                                    </div>
                                </div>

                                <!-- Question List -->
                                <div class="questions-card">
                                    <div class="card-header">Danh sách câu hỏi</div>
                                    <table class="q-table">
                                        <thead>
                                            <tr>
                                                <th style="width: 80px">STT</th>
                                                <th>Nội dung (rút gọn)</th>
                                                <th style="width: 120px">Điểm</th>
                                                <th style="width: 150px">Kết quả</th>
                                                <th style="width: 80px; text-align: center;">Chi tiết</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="q" items="${questions}" varStatus="loop">
                                                <%-- Logic checking --%>
                                                    <c:set var="userSelected" value="${savedAnswers[q.questionId]}" />
                                                    <c:set var="status" value="skipped" />
                                                    <c:set var="statusText" value="Bỏ qua" />

                                                    <c:if test="${not empty userSelected}">
                                                        <c:set var="correctCount" value="0" />
                                                        <c:set var="userCorrectCount" value="0" />
                                                        <c:forEach var="a" items="${q.answers}">
                                                            <c:if test="${a.correct}">
                                                                <c:set var="correctCount" value="${correctCount + 1}" />
                                                            </c:if>
                                                            <c:if
                                                                test="${a.correct && fn:contains(userSelected, a.answerId)}">
                                                                <c:set var="userCorrectCount"
                                                                    value="${userCorrectCount + 1}" />
                                                            </c:if>
                                                        </c:forEach>
                                                        <c:choose>
                                                            <c:when
                                                                test="${correctCount == fn:length(userSelected) && correctCount == userCorrectCount}">
                                                                <c:set var="status" value="correct" />
                                                                <c:set var="statusText" value="Đúng" />
                                                            </c:when>
                                                            <c:otherwise>
                                                                <c:set var="status" value="wrong" />
                                                                <c:set var="statusText" value="Sai" />
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:if>

                                                    <tr>
                                                        <td><strong>#${loop.index + 1}</strong></td>
                                                        <td
                                                            style="white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 300px;">
                                                            ${fn:substring(q.content.replaceAll("<[^>]*>", ""), 0,
                                                                60)}${fn:length(q.content) > 60 ? '...' : ''}
                                                        </td>
                                                        <td>${q.points}</td>
                                                        <td>
                                                            <span class="status-badge ${status}">
                                                                <i data-lucide="${status == 'correct' ? 'check' : (status == 'wrong' ? 'x' : 'minus')}"
                                                                    style="width: 12px; height: 12px;"></i>
                                                                ${statusText}
                                                            </span>
                                                        </td>
                                                        <td style="text-align: center;">
                                                            <button class="view-btn"
                                                                onclick="openModal('modal-${loop.index}')">
                                                                <i data-lucide="eye"
                                                                    style="width: 16px; height: 16px;"></i>
                                                            </button>
                                                        </td>
                                                    </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>

                            <!-- Modals -->
                            <c:forEach var="q" items="${questions}" varStatus="loop">
                                <div class="modal-overlay" id="modal-${loop.index}">
                                    <div class="modal-content">
                                        <div class="modal-header">
                                            <div class="modal-title">
                                                <span
                                                    style="background: #e2e8f0; width: 32px; height: 32px; display: flex; align-items: center; justify-content: center; border-radius: 8px; font-size: 14px;">${loop.index
                                                    + 1}</span>
                                                <span style="margin-left: 10px">Chi tiết câu hỏi</span>
                                            </div>
                                            <button class="modal-close" onclick="closeModal('modal-${loop.index}')">
                                                <i data-lucide="x"></i>
                                            </button>
                                        </div>
                                        <div class="modal-body">
                                            <div class="q-text">${q.content}</div>

                                            <div class="option-list">
                                                <c:set var="letters" value="A,B,C,D,E,F,G,H,I,J" />
                                                <c:set var="letterArray" value="${fn:split(letters, ',')}" />
                                                <c:set var="userSelected" value="${savedAnswers[q.questionId]}" />

                                                <c:forEach var="a" items="${q.answers}" varStatus="aloop">
                                                    <c:set var="isSelected"
                                                        value="${fn:contains(userSelected, a.answerId)}" />
                                                    <c:set var="isCorrect" value="${a.correct}" />

                                                    <%-- Determine visual class --%>
                                                        <c:set var="optClass" value="" />
                                                        <c:if test="${isCorrect}">
                                                            <c:set var="optClass" value="correct" />
                                                        </c:if>
                                                        <c:if test="${isSelected}">
                                                            <c:choose>
                                                                <c:when test="${isCorrect}">
                                                                    <c:set var="optClass" value="user-correct" />
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <c:set var="optClass" value="user-wrong" />
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:if>

                                                        <div class="option-item ${optClass}">
                                                            <div class="opt-letter">${letterArray[aloop.index]}</div>
                                                            <div class="opt-content">
                                                                ${a.content}
                                                                <c:if test="${isSelected}">
                                                                    <div
                                                                        class="status-msg ${isCorrect ? 'text-correct' : 'text-wrong'}">
                                                                        <i data-lucide="${isCorrect ? 'check' : 'x'}"
                                                                            style="width: 12px; height: 12px; vertical-align: middle;"></i>
                                                                        Người học đã chọn
                                                                    </div>
                                                                </c:if>
                                                            </div>
                                                        </div>
                                                </c:forEach>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>

                            <script>
                                lucide.createIcons();

                                function openModal(id) {
                                    document.getElementById(id).classList.add('active');
                                    document.body.style.overflow = 'hidden';
                                }

                                function closeModal(id) {
                                    document.getElementById(id).classList.remove('active');
                                    document.body.style.overflow = 'auto';
                                }

                                // Close on click outside
                                document.querySelectorAll('.modal-overlay').forEach(overlay => {
                                    overlay.addEventListener('click', (e) => {
                                        if (e.target === overlay) {
                                            closeModal(overlay.id);
                                        }
                                    });
                                });

                                // ESC to close
                                document.addEventListener('keydown', (e) => {
                                    if (e.key === 'Escape') {
                                        document.querySelectorAll('.modal-overlay.active').forEach(overlay => {
                                            closeModal(overlay.id);
                                        });
                                    }
                                });
                            </script>

                        </body>

                        </html>