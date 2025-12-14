package com.exam.dao;

import com.exam.model.Result;
import com.exam.utils.DBContext;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ResultDAO {

    public List<Result> getAllResults() {
        List<Result> list = new ArrayList<>();
        String sql = """
                    SELECT r.*, e.title as exam_title, e.pass_score, e.total_points as total_score,
                        s.subject_name, u.full_name as student_name,
                        u.student_code, c.class_name
                    FROM results r
                    JOIN exams e ON r.exam_id = e.exam_id
                    LEFT JOIN subjects s ON e.subject_id = s.subject_id
                    JOIN users u ON r.user_id = u.user_id
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    ORDER BY r.created_at DESC
                """;
        try (Connection conn = DBContext.getConnection();
                Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapResult(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Result> getResultsByExam(int examId) {
        List<Result> list = new ArrayList<>();
        String sql = """
                    SELECT r.*, e.title as exam_title, e.pass_score, e.total_points as total_score,
                        s.subject_name, u.full_name as student_name,
                        u.student_code, c.class_name
                    FROM results r
                    JOIN exams e ON r.exam_id = e.exam_id
                    LEFT JOIN subjects s ON e.subject_id = s.subject_id
                    JOIN users u ON r.user_id = u.user_id
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    WHERE r.exam_id = ?
                    ORDER BY r.score DESC, r.submit_time ASC
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapResult(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Result> getResultsByStudent(int userId) {
        List<Result> list = new ArrayList<>();
        String sql = """
                    SELECT r.*, e.title as exam_title, e.pass_score, e.total_points as total_score,
                        s.subject_name, u.full_name as student_name,
                        u.student_code, c.class_name
                    FROM results r
                    JOIN exams e ON r.exam_id = e.exam_id
                    LEFT JOIN subjects s ON e.subject_id = s.subject_id
                    JOIN users u ON r.user_id = u.user_id
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    WHERE r.user_id = ?
                    ORDER BY r.created_at DESC
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapResult(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Result> searchResults(Integer examId, Integer classId, String status) {
        List<Result> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("""
                    SELECT r.*, e.title as exam_title, e.pass_score, e.total_points as total_score,
                        s.subject_name, u.full_name as student_name,
                        u.student_code, c.class_name
                    FROM results r
                    JOIN exams e ON r.exam_id = e.exam_id
                    LEFT JOIN subjects s ON e.subject_id = s.subject_id
                    JOIN users u ON r.user_id = u.user_id
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    WHERE 1=1
                """);

        List<Object> params = new ArrayList<>();
        if (examId != null && examId > 0) {
            sql.append(" AND r.exam_id = ?");
            params.add(examId);
        }
        if (classId != null && classId > 0) {
            sql.append(" AND u.class_id = ?");
            params.add(classId);
        }
        if (status != null && !status.isEmpty()) {
            sql.append(" AND r.status = ?");
            params.add(status);
        }
        sql.append(" ORDER BY r.created_at DESC");

        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapResult(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Result getById(int id) {
        String sql = """
                    SELECT r.*, e.title as exam_title, e.pass_score, e.total_points as total_score,
                        s.subject_name, u.full_name as student_name,
                        u.student_code, c.class_name
                    FROM results r
                    JOIN exams e ON r.exam_id = e.exam_id
                    LEFT JOIN subjects s ON e.subject_id = s.subject_id
                    JOIN users u ON r.user_id = u.user_id
                    LEFT JOIN classes c ON u.class_id = c.class_id
                    WHERE r.result_id = ?
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapResult(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean delete(int id) {
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement("DELETE FROM results WHERE result_id = ?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Statistics
    public int countByExam(int examId) {
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn
                        .prepareStatement("SELECT COUNT(*) FROM results WHERE exam_id = ? AND status = 'SUBMITTED'")) {
            ps.setInt(1, examId);
            ResultSet rs = ps.executeQuery();
            if (rs.next())
                return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public float getAverageScore(int examId) {
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(
                        "SELECT AVG(score) FROM results WHERE exam_id = ? AND status = 'SUBMITTED'")) {
            ps.setInt(1, examId);
            ResultSet rs = ps.executeQuery();
            if (rs.next())
                return rs.getFloat(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countPassed(int examId) {
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn
                        .prepareStatement("SELECT COUNT(*) FROM results WHERE exam_id = ? AND is_passed = 1")) {
            ps.setInt(1, examId);
            ResultSet rs = ps.executeQuery();
            if (rs.next())
                return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int create(Result r) {
        // Tính attempt number
        int attempts = countAttempts(r.getUserId(), r.getExamId()) + 1;
        
        String sql = """
            INSERT INTO results (exam_id, user_id, attempt_number, score, total_questions, correct_answers,
                is_passed, status, start_time)
            VALUES (?, ?, ?, 0, ?, 0, 0, 'IN_PROGRESS', ?)
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, r.getExamId());
            ps.setInt(2, r.getUserId());
            ps.setInt(3, attempts);
            ps.setInt(4, r.getTotalQuestions());
            ps.setTimestamp(5, r.getStartTime());
            
            ps.executeUpdate();
            ResultSet rs = ps.getGeneratedKeys();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    public boolean updateSubmission(int resultId, float score, int correctAnswers, boolean isPassed, Timestamp submitTime, int timeSpent) {
        String sql = """
            UPDATE results SET score = ?, correct_answers = ?, is_passed = ?,
                status = 'SUBMITTED', submit_time = ?, time_spent = ?
            WHERE result_id = ?
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setFloat(1, score);
            ps.setInt(2, correctAnswers);
            ps.setBoolean(3, isPassed);
            ps.setTimestamp(4, submitTime);
            ps.setInt(5, timeSpent);
            ps.setInt(6, resultId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    /**
     * Đếm số kỳ thi đã hoàn thành của sinh viên
     */
    public int countCompletedExams(int userId) {
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(
                        "SELECT COUNT(DISTINCT exam_id) FROM results WHERE user_id = ? AND status = 'SUBMITTED'")) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    /**
     * Đếm số lần thi của sinh viên cho 1 kỳ thi
     */
    public int countAttempts(int userId, int examId) {
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(
                        "SELECT COUNT(*) FROM results WHERE user_id = ? AND exam_id = ?")) {
            ps.setInt(1, userId);
            ps.setInt(2, examId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    /**
     * Lấy kết quả đang làm dở (nếu có)
     */
    public Result getOngoingResult(int userId, int examId) {
        String sql = """
            SELECT r.*, e.title as exam_title, u.full_name as student_name,
                u.student_code, c.class_name
            FROM results r
            JOIN exams e ON r.exam_id = e.exam_id
            JOIN users u ON r.user_id = u.user_id
            LEFT JOIN classes c ON u.class_id = c.class_id
            WHERE r.user_id = ? AND r.exam_id = ? AND r.status = 'IN_PROGRESS'
        """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, examId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapResult(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    /**
     * Lấy danh sách kết quả theo user (alias cho getResultsByStudent)
     */
    public List<Result> getResultsByUser(int userId) {
        return getResultsByStudent(userId);
    }

    private Result mapResult(ResultSet rs) throws SQLException {
        Result r = new Result();
        r.setResultId(rs.getInt("result_id"));
        r.setExamId(rs.getInt("exam_id"));
        r.setUserId(rs.getInt("user_id"));
        r.setAttemptNumber(rs.getInt("attempt_number"));
        r.setTotalQuestions(rs.getInt("total_questions"));
        r.setCorrectAnswers(rs.getInt("correct_answers"));
        r.setScore(rs.getFloat("score"));
        r.setPassed(rs.getBoolean("is_passed"));
        r.setStatus(rs.getString("status"));
        r.setStartTime(rs.getTimestamp("start_time"));
        r.setSubmitTime(rs.getTimestamp("submit_time"));
        r.setTimeSpent(rs.getInt("time_spent"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setExamTitle(rs.getString("exam_title"));
        r.setStudentName(rs.getString("student_name"));
        r.setStudentCode(rs.getString("student_code"));
        try {
            r.setClassName(rs.getString("class_name"));
            r.setSubjectName(rs.getString("subject_name"));
            r.setPassScore(rs.getFloat("pass_score"));
            r.setTotalScore(rs.getFloat("total_score"));
        } catch (Exception e) {
        }
        return r;
    }
}
