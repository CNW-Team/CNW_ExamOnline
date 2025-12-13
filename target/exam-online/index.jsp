<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%
    // Nếu đã đăng nhập thì redirect
    if (session.getAttribute("currentUser") != null) {
        com.exam.model.User user = (com.exam.model.User) session.getAttribute("currentUser");
        if ("ADMIN".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        } else {
            response.sendRedirect(request.getContextPath() + "/home.jsp");
        }
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng Nhập - Hệ Thống Trắc Nghiệm Online</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tailwind.css">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        .login-bg {
            background: linear-gradient(135deg, var(--color-primary) 0%, var(--color-primary-dark) 50%, #002244 100%);
            min-height: 100vh;
        }
        .login-card {
            backdrop-filter: blur(10px);
            background: rgba(255, 255, 255, 0.95);
        }
        .logo-icon {
            width: 80px;
            height: 80px;
            background: linear-gradient(135deg, var(--color-secondary) 0%, var(--color-primary) 100%);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 1.5rem;
            box-shadow: 0 10px 30px rgba(0, 78, 140, 0.3);
        }
        .input-icon {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--color-neutral);
        }
        .form-input-with-icon {
            padding-left: 3rem;
        }
    </style>
</head>
<body class="login-bg">
    <div class="min-h-screen flex items-center justify-center p-4">
        <div class="login-card rounded-2xl shadow-lg p-8 w-full max-w-md">
            <!-- Logo -->
            <div class="logo-icon">
                <i data-lucide="graduation-cap" style="width: 40px; height: 40px; color: white;"></i>
            </div>
            
            <!-- Title -->
            <div class="text-center mb-8">
                <h1 class="text-2xl font-bold text-primary mb-2">ExamOnline</h1>
                <p class="text-muted">Hệ Thống Trắc Nghiệm Online</p>
            </div>
            
            <!-- Error Message -->
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger flex items-center gap-2 mb-4">
                    <i data-lucide="alert-circle"></i>
                    ${error}
                </div>
            <% } %>
            
            <!-- Login Form -->
            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="form-group">
                    <label class="form-label">Tên đăng nhập</label>
                    <div class="relative">
                        <span class="input-icon"><i data-lucide="user"></i></span>
                        <input type="text" name="username" 
                               class="form-input form-input-with-icon" 
                               placeholder="Nhập tên đăng nhập hoặc mã SV"
                               required autofocus>
                    </div>
                </div>
                
                <div class="form-group">
                    <label class="form-label">Mật khẩu</label>
                    <div class="relative">
                        <span class="input-icon"><i data-lucide="lock"></i></span>
                        <input type="password" name="password" id="password"
                               class="form-input form-input-with-icon" 
                               placeholder="Nhập mật khẩu"
                               required>
                        <button type="button" class="absolute right-3 top-1/2 -translate-y-1/2 text-neutral hover:text-primary"
                                onclick="togglePassword()">
                            <i data-lucide="eye" id="eyeIcon"></i>
                        </button>
                    </div>
                </div>
                
                <div class="flex items-center justify-between mb-6">
                    <label class="flex items-center gap-2 cursor-pointer text-sm">
                        <input type="checkbox" class="form-checkbox">
                        <span class="text-muted">Ghi nhớ đăng nhập</span>
                    </label>
                    <a href="#" class="text-sm text-secondary hover:text-primary">Quên mật khẩu?</a>
                </div>
                
                <button type="submit" class="btn btn-primary w-full py-3 text-base">
                    <i data-lucide="log-in"></i>
                    Đăng nhập
                </button>
            </form>
            
            <!-- Footer -->
            <div class="mt-8 pt-6 border-t text-center">
                <p class="text-sm text-muted">
                    © 2024 Khoa Công nghệ Thông tin
                </p>
            </div>
        </div>
    </div>
    
    <script>
        lucide.createIcons();
        
        function togglePassword() {
            const pwd = document.getElementById('password');
            const icon = document.getElementById('eyeIcon');
            if (pwd.type === 'password') {
                pwd.type = 'text';
                icon.setAttribute('data-lucide', 'eye-off');
            } else {
                pwd.type = 'password';
                icon.setAttribute('data-lucide', 'eye');
            }
            lucide.createIcons();
        }
    </script>
</body>
</html>