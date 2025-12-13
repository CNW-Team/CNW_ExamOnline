package com.exam.dao;

import com.exam.model.Classes;
import com.exam.utils.DBContext;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO cho quản lý lớp học
 */
public class ClassDAO {

    /**
     * Lấy tất cả lớp học
     */
    public List<Classes> getAllClasses() {
        List<Classes> list = new ArrayList<>();
        String sql = """
                    SELECT c.*,
                           (SELECT COUNT(*) FROM users u WHERE u.class_id = c.class_id) as student_count
                    FROM classes c
                    ORDER BY c.created_at DESC
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Classes c = mapResultSet(rs);
                c.setStudentCount(rs.getInt("student_count"));
                list.add(c);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy danh sách lớp đang hoạt động
     */
    public List<Classes> getActiveClasses() {
        List<Classes> list = new ArrayList<>();
        String sql = "SELECT * FROM classes WHERE status = 'ACTIVE' ORDER BY class_name";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSet(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy lớp theo ID
     */
    public Classes getById(int id) {
        String sql = "SELECT * FROM classes WHERE class_id = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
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
     * Lấy lớp theo mã
     */
    public Classes getByCode(String code) {
        String sql = "SELECT * FROM classes WHERE class_code = ?";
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
     * Thêm lớp mới
     */
    public int create(Classes cls) {
        String sql = "INSERT INTO classes (class_code, class_name, department, course_year, status) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, cls.getClassCode());
            ps.setString(2, cls.getClassName());
            ps.setString(3, cls.getDepartment());
            if (cls.getCourseYear() != null) {
                ps.setInt(4, cls.getCourseYear());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setString(5, cls.getStatus() != null ? cls.getStatus() : "ACTIVE");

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
     * Cập nhật lớp
     */
    public boolean update(Classes cls) {
        String sql = "UPDATE classes SET class_code = ?, class_name = ?, department = ?, course_year = ?, status = ? WHERE class_id = ?";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cls.getClassCode());
            ps.setString(2, cls.getClassName());
            ps.setString(3, cls.getDepartment());
            if (cls.getCourseYear() != null) {
                ps.setInt(4, cls.getCourseYear());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setString(5, cls.getStatus());
            ps.setInt(6, cls.getClassId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Xóa lớp (soft delete)
     */
    public boolean delete(int id) {
        String sql = "UPDATE classes SET status = 'INACTIVE' WHERE class_id = ?";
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
     * Đếm số sinh viên trong lớp
     */
    public int countStudents(int classId) {
        String sql = "SELECT COUNT(*) FROM users WHERE class_id = ? AND role = 'STUDENT'";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, classId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Tìm kiếm lớp
     */
    public List<Classes> search(String keyword) {
        List<Classes> list = new ArrayList<>();
        String sql = """
                    SELECT c.*,
                           (SELECT COUNT(*) FROM users u WHERE u.class_id = c.class_id) as student_count
                    FROM classes c
                    WHERE c.class_code LIKE ? OR c.class_name LIKE ? OR c.department LIKE ?
                    ORDER BY c.class_name
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            String pattern = "%" + keyword + "%";
            ps.setString(1, pattern);
            ps.setString(2, pattern);
            ps.setString(3, pattern);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Classes c = mapResultSet(rs);
                    c.setStudentCount(rs.getInt("student_count"));
                    list.add(c);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Helper: Map ResultSet to Classes object
     */
    private Classes mapResultSet(ResultSet rs) throws SQLException {
        Classes c = new Classes();
        c.setClassId(rs.getInt("class_id"));
        c.setClassCode(rs.getString("class_code"));
        c.setClassName(rs.getString("class_name"));
        c.setDepartment(rs.getString("department"));
        c.setCourseYear(rs.getObject("course_year") != null ? rs.getInt("course_year") : null);
        c.setStatus(rs.getString("status"));
        c.setCreatedAt(rs.getTimestamp("created_at"));
        return c;
    }
    
    /**
     * Lấy danh sách khoa (distinct) để làm dropdown
     */
    public List<String> getDepartments() {
        List<String> list = new ArrayList<>();
        String sql = "SELECT DISTINCT department FROM classes WHERE department IS NOT NULL AND department != '' ORDER BY department";
        try (Connection conn = DBContext.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(rs.getString("department"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
