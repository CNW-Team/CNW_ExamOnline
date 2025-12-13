-- ============================================================
-- MIGRATION SCRIPT: Cập nhật cấu trúc bảng hiện có
-- ============================================================

USE exam_db;

-- Thêm các cột thiếu vào bảng users
ALTER TABLE users 
    ADD COLUMN IF NOT EXISTS email VARCHAR(100) UNIQUE AFTER full_name,
    ADD COLUMN IF NOT EXISTS phone VARCHAR(20) AFTER email,
    ADD COLUMN IF NOT EXISTS student_code VARCHAR(20) UNIQUE AFTER phone,
    ADD COLUMN IF NOT EXISTS class_id INT NULL AFTER role,
    ADD COLUMN IF NOT EXISTS avatar_url VARCHAR(255) AFTER class_id,
    ADD COLUMN IF NOT EXISTS status ENUM('ACTIVE', 'INACTIVE', 'BANNED') DEFAULT 'ACTIVE' AFTER avatar_url,
    ADD COLUMN IF NOT EXISTS last_login TIMESTAMP NULL AFTER status,
    ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP AFTER created_at;

-- Thêm indexes nếu chưa có
CREATE INDEX IF NOT EXISTS idx_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_student_code ON users(student_code);
CREATE INDEX IF NOT EXISTS idx_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_status ON users(status);

-- Thêm foreign key cho class_id nếu chưa có
-- ALTER TABLE users ADD CONSTRAINT fk_users_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE SET NULL;

-- Cập nhật dữ liệu mẫu
INSERT INTO system_settings (setting_key, setting_value, description) VALUES
('site_name', 'Hệ Thống Trắc Nghiệm Online', 'Tên website'),
('max_file_size', '10485760', 'Kích thước file tối đa (bytes) = 10MB'),
('allowed_extensions', 'jpg,jpeg,png,gif,mp3,mp4', 'Định dạng file cho phép'),
('session_timeout', '3600', 'Thời gian timeout session (giây)')
ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

-- Cập nhật admin mặc định
UPDATE users SET email = 'admin@example.com', status = 'ACTIVE' WHERE username = 'admin';

SELECT 'Migration completed successfully!' AS Message;
