<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fn" uri="jakarta.tags.functions"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%@ page isELIgnored="false"%>
<% if (session.getAttribute("currentUser")==null) { response.sendRedirect(request.getContextPath() + "/index.jsp"); return; } %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết đề thi - ${exam.title}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        .exam-header-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 24px;
            border-radius: 12px;
            margin-bottom: 24px;
        }
        .question-card {
            background: white;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 16px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 1px 3px rgba(0,0,0,0.05);
        }
        .question-number {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 32px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 50%;
            font-weight: bold;
            font-size: 14px;
            margin-right: 12px;
        }
        .question-content {
            font-size: 16px;
            font-weight: 500;
            line-height: 1.6;
            margin-bottom: 16px;
            color: #1e293b;
        }
        .answer-option {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 8px;
            border: 1px solid #e2e8f0;
            background: white;
        }
        .answer-option.correct {
            background: #dcfce7;
            border-color: #86efac;
        }
        .answer-letter {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 28px;
            height: 28px;
            border-radius: 50%;
            font-weight: 600;
            font-size: 13px;
            flex-shrink: 0;
            background: #f1f5f9;
            color: #64748b;
        }
        .answer-option.correct .answer-letter {
            background: #22c55e;
            color: white;
        }
        .answer-content {
            flex: 1;
            line-height: 1.5;
        }
        .answer-option.correct .answer-content {
            color: #166534;
            font-weight: 500;
        }
        .explanation-box {
            background: #fffbeb;
            border: 1px solid #fcd34d;
            border-radius: 8px;
            padding: 16px;
            margin-top: 16px;
        }
        .explanation-title {
            display: flex;
            align-items: center;
            gap: 8px;
            font-weight: 600;
            color: #92400e;
            margin-bottom: 8px;
        }
        .explanation-content {
            color: #78350f;
            line-height: 1.6;
        }
        .exam-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
            gap: 12px;
            margin-top: 16px;
        }
        .stat-item {
            background: rgba(255,255,255,0.15);
            padding: 12px;
            border-radius: 8px;
            text-align: center;
        }
        .stat-value {
            font-size: 24px;
            font-weight: bold;
        }
        .stat-label {
            font-size: 12px;
            opacity: 0.9;
        }
        .no-questions {
            text-align: center;
            padding: 60px 20px;
            background: #f8fafc;
            border-radius: 12px;
            color: #64748b;
        }
        @media print {
            .no-print { display: none !important; }
            .exam-header-card { print-color-adjust: exact; -webkit-print-color-adjust: exact; }
            .question-card { break-inside: avoid; }
        }
    </style>
</head>
<body class="bg-neutral-light">
    <div class="admin-layout">
        <jsp:include page="/admin/includes/sidebar.jsp" />

        <main class="main-content">
            <header class="top-header">
                <h1 class="page-title">Chi tiết đề thi</h1>
                <div class="user-menu">
                    <div class="flex items-center gap-2">
                        <div class="user-avatar">${fn:substring(sessionScope.currentUser.fullName, 0, 1)}</div>
                        <span class="text-sm font-medium">${sessionScope.currentUser.fullName}</span>
                    </div>
                </div>
            </header>

            <div class="content-area">
                <!-- Back button -->
                <div class="mb-4 no-print flex items-center gap-2">
                    <a href="${pageContext.request.contextPath}/admin/exams" class="btn btn-ghost">
                        <i data-lucide="arrow-left"></i> Quay lại
                    </a>
                    <a href="${pageContext.request.contextPath}/admin/exams?action=edit&id=${exam.examId}" class="btn btn-outline-primary">
                        <i data-lucide="edit-2"></i> Sửa đề
                    </a>
                    <button onclick="window.print()" class="btn btn-outline-primary">
                        <i data-lucide="printer"></i> In đề thi
                    </button>
                </div>

                <!-- Exam Header Card -->
                <div class="exam-header-card">
                    <div class="flex items-start justify-between">
                        <div>
                            <div class="text-sm opacity-80 mb-1">Mã đề: ${exam.examCode}</div>
                            <h2 style="font-size: 22px; font-weight: bold; margin: 0 0 8px 0;">${exam.title}</h2>
                            <div class="flex items-center gap-3 text-sm">
                                <span><i data-lucide="book" class="w-4 h-4 inline"></i> ${exam.subjectName}</span>
                                <span>•</span>
                                <span><i data-lucide="clock" class="w-4 h-4 inline"></i> ${exam.duration} phút</span>
                            </div>
                        </div>
                    </div>
                    
                    <div class="exam-stats">
                        <div class="stat-item">
                            <div class="stat-value">${fn:length(questions)}</div>
                            <div class="stat-label">Câu hỏi</div>
                        </div>
                        <div class="stat-item">
                            <div class="stat-value">${exam.totalPoints}</div>
                            <div class="stat-label">Tổng điểm</div>
                        </div>
                        <div class="stat-item">
                            <div class="stat-value">${exam.passScore}</div>
                            <div class="stat-label">Điểm đạt</div>
                        </div>
                        <div class="stat-item">
                            <div class="stat-value">${exam.status}</div>
                            <div class="stat-label">Trạng thái</div>
                        </div>
                    </div>
                    
                    <c:if test="${not empty exam.description}">
                        <div style="margin-top: 16px; padding-top: 16px; border-top: 1px solid rgba(255,255,255,0.2);">
                            <strong>Mô tả:</strong> ${exam.description}
                        </div>
                    </c:if>
                </div>

                <!-- Questions -->
                <c:choose>
                    <c:when test="${empty questions}">
                        <div class="no-questions">
                            <i data-lucide="file-question" style="width: 48px; height: 48px; margin: 0 auto 16px;"></i>
                            <h3>Chưa có câu hỏi nào</h3>
                            <p>Đề thi này chưa được gán câu hỏi. Hãy chỉnh sửa đề để thêm câu hỏi.</p>
                            <a href="${pageContext.request.contextPath}/admin/exams?action=edit&id=${exam.examId}" class="btn btn-primary mt-4">
                                <i data-lucide="plus"></i> Thêm câu hỏi
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:set var="letters" value="A,B,C,D,E,F,G,H,I,J"/>
                        <c:set var="letterArray" value="${fn:split(letters, ',')}"/>
                        
                        <c:forEach var="q" items="${questions}" varStatus="qIdx">
                            <div class="question-card">
                                <!-- Question header -->
                                <div class="flex items-start mb-3">
                                    <span class="question-number">${qIdx.count}</span>
                                    <div class="flex-1">
                                        <div class="flex items-center gap-2 mb-2">
                                            <span class="badge ${q.level == 'EASY' ? 'badge-success' : q.level == 'HARD' ? 'badge-danger' : 'badge-warning'}">
                                                ${q.level == 'EASY' ? 'Dễ' : q.level == 'HARD' ? 'Khó' : 'T.Bình'}
                                            </span>
                                            <span class="badge badge-neutral">${q.questionType == 'MULTI' ? 'Nhiều đáp án' : '1 đáp án'}</span>
                                            <span class="text-xs text-muted">${q.points} điểm</span>
                                        </div>
                                    </div>
                                </div>
                                
                                <!-- Question content -->
                                <div class="question-content">${q.content}</div>
                                
                                <!-- Answers -->
                                <div class="answers">
                                    <c:forEach var="ans" items="${q.answers}" varStatus="ansIdx">
                                        <div class="answer-option ${ans.correct ? 'correct' : ''}">
                                            <span class="answer-letter">${letterArray[ansIdx.index]}</span>
                                            <span class="answer-content">${ans.content}</span>
                                            <c:if test="${ans.correct}">
                                                <i data-lucide="check-circle" style="color: #22c55e; width: 20px; height: 20px; flex-shrink: 0;"></i>
                                            </c:if>
                                        </div>
                                    </c:forEach>
                                </div>
                                
                                <!-- Explanation -->
                                <c:if test="${not empty q.explanation}">
                                    <div class="explanation-box">
                                        <div class="explanation-title">
                                            <i data-lucide="lightbulb" class="w-5 h-5"></i>
                                            Giải thích
                                        </div>
                                        <div class="explanation-content">${q.explanation}</div>
                                    </div>
                                </c:if>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>
        </main>
    </div>

    <script>lucide.createIcons();</script>
</body>
</html>