package com.exam.dao;

import com.exam.model.User;
import com.exam.utils.DBContext;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO đầy đủ cho quản lý người dùng
 */
public class UserDAO {

    /**
     * Xác thực đăng nhập
     */
    public User login(String username, String password) {
        String sql = "SELECT * FROM users WHERE username = ? AND password = ? AND status = 'ACTIVE'";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    // Cập nhật last_login
                    updateLastLogin(rs.getInt("user_id"));
                    return mapResultSet(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Lấy tất cả sinh viên (có thông tin lớp)
     */
    public List<User> getAllStudents() {
        List<User> list = new ArrayList<>();
        String sql = """
                    SELECT u.*, c.class_name
                    FROM users u
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    WHERE u.role = 'STUDENT'
                    ORDER BY u.created_at DESC
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                User u = mapResultSet(rs);
                u.setClassName(rs.getString("class_name"));
                list.add(u);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy sinh viên theo lớp
     */
    public List<User> getStudentsByClass(int classId) {
        List<User> list = new ArrayList<>();
        String sql = """
                    SELECT u.*, c.class_name
                    FROM users u
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    WHERE u.role = 'STUDENT' AND u.class_id = ?
                    ORDER BY u.full_name
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, classId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    User u = mapResultSet(rs);
                    u.setClassName(rs.getString("class_name"));
                    list.add(u);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy user theo ID
     */
    public User getById(int id) {
        String sql = """
                    SELECT u.*, c.class_name
                    FROM users u
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    WHERE u.user_id = ?
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User u = mapResultSet(rs);
                    u.setClassName(rs.getString("class_name"));
                    return u;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Lấy user theo username
     */
    public User getByUsername(String username) {
        String sql = "SELECT * FROM users WHERE username = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSet(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Lấy user theo mã sinh viên
     */
    public User getByStudentCode(String code) {
        String sql = "SELECT * FROM users WHERE student_code = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSet(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Thêm sinh viên mới
     */
    public int create(User user) {
        String sql = """
                    INSERT INTO users (username, password, full_name, email, phone, student_code, role, class_id, status)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getPassword());
            ps.setString(3, user.getFullName());
            ps.setString(4, user.getEmail());
            ps.setString(5, user.getPhone());
            ps.setString(6, user.getStudentCode());
            ps.setString(7, user.getRole() != null ? user.getRole() : "STUDENT");
            if (user.getClassId() != null) {
                ps.setInt(8, user.getClassId());
            } else {
                ps.setNull(8, Types.INTEGER);
            }
            ps.setString(9, user.getStatus() != null ? user.getStatus() : "ACTIVE");

            int affectedRows = ps.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1;
    }

    /**
     * Cập nhật sinh viên
     */
    public boolean update(User user) {
        String sql = """
                    UPDATE users SET full_name = ?, email = ?, phone = ?, student_code = ?, class_id = ?, status = ?
                    WHERE user_id = ?
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPhone());
            ps.setString(4, user.getStudentCode());
            if (user.getClassId() != null) {
                ps.setInt(5, user.getClassId());
            } else {
                ps.setNull(5, Types.INTEGER);
            }
            ps.setString(6, user.getStatus());
            ps.setInt(7, user.getUserId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Đổi mật khẩu
     */
    public boolean changePassword(int userId, String newPassword) {
        String sql = "UPDATE users SET password = ? WHERE user_id = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newPassword);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Khóa/Mở khóa tài khoản
     */
    public boolean updateStatus(int userId, String status) {
        String sql = "UPDATE users SET status = ? WHERE user_id = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Xóa sinh viên
     */
    public boolean delete(int id) {
        String sql = "DELETE FROM users WHERE user_id = ? AND role = 'STUDENT'";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Tìm kiếm sinh viên
     */
    public List<User> searchStudents(String keyword) {
        return searchStudents(keyword, null);
    }

    /**
     * Tìm kiếm sinh viên với filter classId
     */
    public List<User> searchStudents(String keyword, Integer classId) {
        List<User> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("""
                    SELECT u.*, c.class_name
                    FROM users u
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    WHERE u.role = 'STUDENT'
                """);

        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.isEmpty()) {
            sql.append(" AND (u.student_code LIKE ? OR u.full_name LIKE ? OR u.email LIKE ?)");
            String pattern = "%" + keyword + "%";
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
        }

        if (classId != null) {
            sql.append(" AND u.class_id = ?");
            params.add(classId);
        }

        sql.append(" ORDER BY u.full_name");

        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                Object param = params.get(i);
                if (param instanceof String) {
                    ps.setString(i + 1, (String) param);
                } else if (param instanceof Integer) {
                    ps.setInt(i + 1, (Integer) param);
                }
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    User u = mapResultSet(rs);
                    u.setClassName(rs.getString("class_name"));
                    list.add(u);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Reset mật khẩu về mặc định (123456)
     */
    public boolean resetPassword(int userId) {
        return changePassword(userId, "123456");
    }

    /**
     * Cập nhật last_login
     */
    private void updateLastLogin(int userId) {
        String sql = "UPDATE users SET last_login = CURRENT_TIMESTAMP WHERE user_id = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Helper: Map ResultSet to User object
     */
    private User mapResultSet(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserId(rs.getInt("user_id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        u.setPhone(rs.getString("phone"));
        u.setStudentCode(rs.getString("student_code"));
        u.setRole(rs.getString("role"));
        u.setClassId(rs.getObject("class_id") != null ? rs.getInt("class_id") : null);
        u.setAvatarUrl(rs.getString("avatar_url"));
        u.setStatus(rs.getString("status"));
        u.setLastLogin(rs.getTimestamp("last_login"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        u.setUpdatedAt(rs.getTimestamp("updated_at"));
        return u;
    }
}