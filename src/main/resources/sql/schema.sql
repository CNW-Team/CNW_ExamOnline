-- ============================================================
-- HỆ THỐNG TRẮC NGHIỆM ONLINE - DATABASE SCHEMA HOÀN THIỆN
-- ============================================================

-- Tạo database nếu chưa tồn tại
CREATE DATABASE IF NOT EXISTS exam_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE exam_db;

-- 1. BẢNG MÔN HỌC
CREATE TABLE IF NOT EXISTS subjects (
    subject_id INT AUTO_INCREMENT PRIMARY KEY,
    subject_code VARCHAR(20) UNIQUE NOT NULL,      -- Mã môn: TOEIC, GRAMMAR
    subject_name VARCHAR(100) NOT NULL,
    description TEXT,
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_code (subject_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. BẢNG LỚP HỌC
CREATE TABLE IF NOT EXISTS classes (
    class_id INT AUTO_INCREMENT PRIMARY KEY,
    class_code VARCHAR(20) UNIQUE NOT NULL,        -- CNTT_K15
    class_name VARCHAR(100) NOT NULL,
    department VARCHAR(100),                       -- Khoa: CNTT, KINH TẾ
    course_year INT,                               -- Khóa: 2020, 2021
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_code (class_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. BẢNG NGƯỜI DÙNG (Admin + Student)
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,                -- BCrypt hash
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    student_code VARCHAR(20) UNIQUE,               -- Mã SV (nếu là student)
    role ENUM('ADMIN', 'STUDENT') DEFAULT 'STUDENT',
    class_id INT NULL,
    avatar_url VARCHAR(255),
    status ENUM('ACTIVE', 'INACTIVE', 'BANNED') DEFAULT 'ACTIVE',
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE SET NULL,
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_student_code (student_code),
    INDEX idx_role (role),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. BẢNG NHÓM CÂU HỎI (Cho đọc hiểu/nghe)
CREATE TABLE IF NOT EXISTS question_groups (
    group_id INT AUTO_INCREMENT PRIMARY KEY,
    subject_id INT NOT NULL,
    title VARCHAR(200),                            -- Tiêu đề đoạn văn
    content_text TEXT,                             -- Nội dung bài đọc
    media_url VARCHAR(500),                        -- URL file audio/image
    media_type ENUM('AUDIO', 'IMAGE', 'VIDEO', 'NONE') DEFAULT 'NONE',
    level ENUM('EASY', 'MEDIUM', 'HARD') DEFAULT 'MEDIUM',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_subject (subject_id),
    INDEX idx_level (level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. BẢNG CÂU HỎI
CREATE TABLE IF NOT EXISTS questions (
    question_id INT AUTO_INCREMENT PRIMARY KEY,
    subject_id INT NOT NULL,
    group_id INT NULL,                             -- NULL = câu đơn
    content TEXT NOT NULL,
    question_type ENUM('SINGLE', 'MULTI', 'FILL_IN') DEFAULT 'SINGLE',
    level ENUM('EASY', 'MEDIUM', 'HARD') DEFAULT 'MEDIUM',
    media_url VARCHAR(500),                        -- Media riêng của câu
    explanation TEXT,                              -- Giải thích đáp án
    tags VARCHAR(255),                             -- grammar,tense,past_simple
    points FLOAT DEFAULT 1.0,                      -- Điểm mặc định
    usage_count INT DEFAULT 0,                     -- Số lần được dùng
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (group_id) REFERENCES question_groups(group_id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_subject (subject_id),
    INDEX idx_group (group_id),
    INDEX idx_type (question_type),
    INDEX idx_level (level),
    INDEX idx_status (status),
    FULLTEXT idx_tags (tags)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. BẢNG ĐÁP ÁN
CREATE TABLE IF NOT EXISTS answers (
    answer_id INT AUTO_INCREMENT PRIMARY KEY,
    question_id INT NOT NULL,
    content TEXT NOT NULL,                         -- Nội dung hoặc URL ảnh
    content_type ENUM('TEXT', 'IMAGE', 'MIXED') DEFAULT 'TEXT',
    is_correct TINYINT(1) DEFAULT 0,
    answer_order INT DEFAULT 0,                    -- Thứ tự hiển thị
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE,
    INDEX idx_question (question_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. BẢNG ĐỀ THI
CREATE TABLE IF NOT EXISTS exams (
    exam_id INT AUTO_INCREMENT PRIMARY KEY,
    exam_code VARCHAR(50) UNIQUE NOT NULL,         -- Mã đề: TOEIC_2024_01
    title VARCHAR(200) NOT NULL,
    subject_id INT NOT NULL,
    description TEXT,
    instructions TEXT,                             -- Hướng dẫn làm bài
    duration INT NOT NULL,                         -- Thời gian (phút)
    total_questions INT DEFAULT 0,                 -- Tổng số câu
    total_points FLOAT DEFAULT 0,                  -- Tổng điểm
    pass_score FLOAT DEFAULT 5.0,                  -- Điểm đạt
    max_attempts INT DEFAULT 1,                    -- Số lần thi tối đa
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    is_shuffle_questions TINYINT(1) DEFAULT 1,     -- Đảo câu hỏi
    is_shuffle_answers TINYINT(1) DEFAULT 1,       -- Đảo đáp án
    show_result_immediately TINYINT(1) DEFAULT 1,  -- Hiện kết quả ngay
    show_correct_answers TINYINT(1) DEFAULT 0,     -- Hiện đáp án đúng
    allow_review TINYINT(1) DEFAULT 1,             -- Cho xem lại bài
    status ENUM('DRAFT', 'PUBLISHED', 'CLOSED') DEFAULT 'DRAFT',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_subject (subject_id),
    INDEX idx_status (status),
    INDEX idx_time (start_time, end_time),
    INDEX idx_code (exam_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. BẢNG PHÂN QUYỀN ĐỀ THI CHO LỚP
CREATE TABLE IF NOT EXISTS exam_classes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    class_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
    FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE,
    UNIQUE KEY unique_exam_class (exam_id, class_id),
    INDEX idx_exam (exam_id),
    INDEX idx_class (class_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. BẢNG CẤU TRÚC ĐỀ (Random thông minh)
CREATE TABLE IF NOT EXISTS exam_structure (
    structure_id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    subject_id INT NOT NULL,
    group_id INT NULL,                             -- NULL = lấy câu đơn
    question_type ENUM('SINGLE', 'MULTI', 'FILL_IN', 'ANY') DEFAULT 'ANY',
    level ENUM('EASY', 'MEDIUM', 'HARD', 'ANY') DEFAULT 'ANY',
    quantity INT NOT NULL,                         -- Số câu cần lấy
    points_per_question FLOAT DEFAULT 1.0,
    tags VARCHAR(255),                             -- Lọc theo tag
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (group_id) REFERENCES question_groups(group_id) ON DELETE CASCADE,
    INDEX idx_exam (exam_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. BẢNG BỘ ĐỀ ĐÃ RANDOM (Mỗi lần thi)
CREATE TABLE IF NOT EXISTS exam_attempts (
    attempt_id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    user_id INT NOT NULL,
    attempt_number INT DEFAULT 1,                  -- Lần thi thứ mấy
    question_id INT NOT NULL,
    question_order INT NOT NULL,                   -- Thứ tự sau khi shuffle
    points FLOAT DEFAULT 1.0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE,
    INDEX idx_exam_user (exam_id, user_id, attempt_number),
    INDEX idx_question_order (exam_id, user_id, attempt_number, question_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. BẢNG KẾT QUẢ THI (Tổng hợp)
CREATE TABLE IF NOT EXISTS results (
    result_id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    user_id INT NOT NULL,
    attempt_number INT DEFAULT 1,
    total_questions INT DEFAULT 0,
    correct_answers INT DEFAULT 0,
    score FLOAT DEFAULT 0,                         -- Điểm tổng
    is_passed TINYINT(1) DEFAULT 0,
    status ENUM('IN_PROGRESS', 'SUBMITTED', 'EXPIRED') DEFAULT 'IN_PROGRESS',
    start_time DATETIME NOT NULL,
    submit_time DATETIME NULL,
    time_spent INT,                                -- Thời gian làm (giây)
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_exam (exam_id),
    INDEX idx_user (user_id),
    INDEX idx_status (status),
    INDEX idx_exam_user_attempt (exam_id, user_id, attempt_number),
    UNIQUE KEY unique_exam_user_attempt (exam_id, user_id, attempt_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. BẢNG CHI TIẾT BÀI LÀM (Từng câu)
CREATE TABLE IF NOT EXISTS result_details (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    result_id INT NOT NULL,
    question_id INT NOT NULL,
    question_order INT,                            -- Thứ tự câu trong bài thi
    selected_answers TEXT,                         -- JSON array: [1,3,5] cho MULTI
    text_answer TEXT,                              -- Câu trả lời điền từ
    is_correct TINYINT(1) DEFAULT 0,
    points_earned FLOAT DEFAULT 0,
    time_spent INT,                                -- Giây dành cho câu này
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (result_id) REFERENCES results(result_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE,
    INDEX idx_result (result_id),
    INDEX idx_question (question_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. BẢNG LỊCH SỬ HOẠT ĐỘNG (Audit Log)
CREATE TABLE IF NOT EXISTS activity_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100) NOT NULL,                  -- LOGIN, START_EXAM, SUBMIT_EXAM
    entity_type VARCHAR(50),                       -- exam, question, user
    entity_id INT,
    details TEXT,                                  -- JSON data
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_user (user_id),
    INDEX idx_action (action),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 14. BẢNG BÁO CÁO CÂU HỎI SAI
CREATE TABLE IF NOT EXISTS question_reports (
    report_id INT AUTO_INCREMENT PRIMARY KEY,
    question_id INT NOT NULL,
    user_id INT NOT NULL,
    report_type ENUM('WRONG_ANSWER', 'TYPO', 'UNCLEAR', 'OTHER') DEFAULT 'OTHER',
    reason TEXT NOT NULL,
    status ENUM('PENDING', 'REVIEWING', 'RESOLVED', 'REJECTED') DEFAULT 'PENDING',
    admin_note TEXT,
    resolved_by INT,
    resolved_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (resolved_by) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_question (question_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. BẢNG CÀI ĐẶT HỆ THỐNG
CREATE TABLE IF NOT EXISTS system_settings (
    setting_id INT AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    description VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_key (setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- CHÈN DỮ LIỆU MẪU
-- ============================================================

-- Thêm cài đặt hệ thống
INSERT INTO system_settings (setting_key, setting_value, description) VALUES
('site_name', 'Hệ Thống Trắc Nghiệm Online', 'Tên website'),
('max_file_size', '10485760', 'Kích thước file tối đa (bytes) = 10MB'),
('allowed_extensions', 'jpg,jpeg,png,gif,mp3,mp4', 'Định dạng file cho phép'),
('session_timeout', '3600', 'Thời gian timeout session (giây)')
ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

-- Tạo admin mặc định (password: admin123)
INSERT INTO users (username, password, full_name, email, role, status) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Quản Trị Viên', 'admin@example.com', 'ADMIN', 'ACTIVE')
ON DUPLICATE KEY UPDATE full_name = VALUES(full_name);

SELECT 'Database schema created successfully!' AS Message;
