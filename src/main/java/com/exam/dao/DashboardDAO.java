package com.exam.dao;

import com.exam.utils.DBContext;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;

/**
 * DAO để lấy các thống kê cho Dashboard Admin
 */
public class DashboardDAO {

    /**
     * Lấy tất cả thống kê cho dashboard
     */
    public Map<String, Object> getStatistics() {
        Map<String, Object> stats = new HashMap<>();

        try (Connection conn = DBContext.getConnection()) {
            // Tổng số môn học
            stats.put("totalSubjects", safeCount(conn, "SELECT COUNT(*) FROM subjects"));

            // Tổng số câu hỏi
            stats.put("totalQuestions", safeCount(conn, "SELECT COUNT(*) FROM questions"));

            // Tổng số đề thi
            stats.put("totalExams", safeCount(conn, "SELECT COUNT(*) FROM exams"));

            // Đề thi đang mở (PUBLISHED và trong thời gian)
            stats.put("activeExams", safeCount(conn,
                    "SELECT COUNT(*) FROM exams WHERE status = 'PUBLISHED' AND start_time <= NOW() AND end_time >= NOW()"));

            // Tổng số sinh viên
            stats.put("totalStudents", safeCount(conn, "SELECT COUNT(*) FROM users WHERE role = 'STUDENT'"));

            // Sinh viên hoạt động (có status ACTIVE hoặc không có điều kiện nếu lỗi)
            stats.put("activeStudents", safeCount(conn,
                    "SELECT COUNT(*) FROM users WHERE role = 'STUDENT' AND (status = 'ACTIVE' OR status IS NULL)"));

            // Tổng số lớp
            stats.put("totalClasses", safeCount(conn, "SELECT COUNT(*) FROM classes"));

            // Tổng số bài thi đã nộp
            stats.put("totalSubmissions", safeCount(conn, "SELECT COUNT(*) FROM results"));

            // Bài thi đang làm (nếu có cột status)
            stats.put("inProgressExams", 0);

            // Báo cáo lỗi chờ xử lý (bảng có thể chưa tồn tại)
            stats.put("pendingReports", 0);

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return stats;
    }

    /**
     * Helper method để đếm số lượng - trả về 0 nếu có lỗi
     */
    private int safeCount(Connection conn, String sql) {
        try (Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            // Ignore error, return 0
            System.out.println("Query failed: " + sql);
        }
        return 0;
    }
}
