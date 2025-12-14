package com.exam.dao;

import com.exam.model.Exam;
import com.exam.utils.DBContext;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ExamDAO {
    
    public List<Exam> getAllExams() {
        List<Exam> list = new ArrayList<>();
        String sql = """
            SELECT e.*, s.subject_name,
                (SELECT COUNT(*) FROM exam_classes WHERE exam_id = e.exam_id) as student_count,
                (SELECT COUNT(*) FROM results WHERE exam_id = e.exam_id) as attempt_count
            FROM exams e
            LEFT JOIN subjects s ON e.subject_id = s.subject_id
            WHERE e.status != 'DELETED'
            ORDER BY e.created_at DESC
        """;
        try (Connection conn = DBContext.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapExam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    public List<Exam> searchExams(String keyword, Integer subjectId, String status) {
        List<Exam> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("""
            SELECT e.*, s.subject_name,
                (SELECT COUNT(*) FROM exam_classes WHERE exam_id = e.exam_id) as student_count,
                (SELECT COUNT(*) FROM results WHERE exam_id = e.exam_id) as attempt_count
            FROM exams e
            LEFT JOIN subjects s ON e.subject_id = s.subject_id
            WHERE e.status != 'DELETED'
        """);
        
        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.isEmpty()) {
            sql.append(" AND (e.title LIKE ? OR e.exam_code LIKE ?)");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }
        if (subjectId != null && subjectId > 0) {
            sql.append(" AND e.subject_id = ?");
            params.add(subjectId);
        }
        if (status != null && !status.isEmpty()) {
            sql.append(" AND e.status = ?");
            params.add(status);
        }
        sql.append(" ORDER BY e.created_at DESC");
        
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapExam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    public Exam getById(int id) {
        String sql = """
            SELECT e.*, s.subject_name,
                (SELECT COUNT(*) FROM exam_classes WHERE exam_id = e.exam_id) as student_count,
                (SELECT COUNT(*) FROM results WHERE exam_id = e.exam_id) as attempt_count
            FROM exams e
            LEFT JOIN subjects s ON e.subject_id = s.subject_id
            WHERE e.exam_id = ?
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapExam(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    public int create(Exam e) {
        String sql = """
            INSERT INTO exams (exam_code, title, subject_id, description, instructions, duration,
                total_questions, total_points, pass_score, max_attempts, password, start_time, end_time,
                is_shuffle_questions, is_shuffle_answers, show_result_immediately, show_correct_answers,
                allow_review, status, created_by)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, e.getExamCode());
            ps.setString(2, e.getTitle());
            ps.setInt(3, e.getSubjectId());
            ps.setString(4, e.getDescription());
            ps.setString(5, e.getInstructions());
            ps.setInt(6, e.getDuration());
            ps.setInt(7, e.getTotalQuestions());
            ps.setFloat(8, e.getTotalPoints());
            ps.setFloat(9, e.getPassScore());
            ps.setInt(10, e.getMaxAttempts());
            ps.setString(11, e.getPassword());
            ps.setTimestamp(12, e.getStartTime());
            ps.setTimestamp(13, e.getEndTime());
            ps.setBoolean(14, e.isShuffleQuestions());
            ps.setBoolean(15, e.isShuffleAnswers());
            ps.setBoolean(16, e.isShowResultImmediately());
            ps.setBoolean(17, e.isShowCorrectAnswers());
            ps.setBoolean(18, e.isAllowReview());
            ps.setString(19, e.getStatus() != null ? e.getStatus() : "DRAFT");
            ps.setInt(20, e.getCreatedBy());
            
            ps.executeUpdate();
            ResultSet rs = ps.getGeneratedKeys();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException ex) {
            ex.printStackTrace();
            throw new RuntimeException("SQL Error: " + ex.getMessage(), ex);
        }
        return 0;
    }
    
    public boolean update(Exam e) {
        String sql = """
            UPDATE exams SET exam_code=?, title=?, subject_id=?, description=?, instructions=?,
                duration=?, total_questions=?, total_points=?, pass_score=?, max_attempts=?, password=?,
                start_time=?, end_time=?, is_shuffle_questions=?, is_shuffle_answers=?,
                show_result_immediately=?, show_correct_answers=?, allow_review=?, status=?
            WHERE exam_id=?
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, e.getExamCode());
            ps.setString(2, e.getTitle());
            ps.setInt(3, e.getSubjectId());
            ps.setString(4, e.getDescription());
            ps.setString(5, e.getInstructions());
            ps.setInt(6, e.getDuration());
            ps.setInt(7, e.getTotalQuestions());
            ps.setFloat(8, e.getTotalPoints());
            ps.setFloat(9, e.getPassScore());
            ps.setInt(10, e.getMaxAttempts());
            ps.setString(11, e.getPassword());
            ps.setTimestamp(12, e.getStartTime());
            ps.setTimestamp(13, e.getEndTime());
            ps.setBoolean(14, e.isShuffleQuestions());
            ps.setBoolean(15, e.isShuffleAnswers());
            ps.setBoolean(16, e.isShowResultImmediately());
            ps.setBoolean(17, e.isShowCorrectAnswers());
            ps.setBoolean(18, e.isAllowReview());
            ps.setString(19, e.getStatus());
            ps.setInt(20, e.getExamId());
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            throw new RuntimeException("SQL Error: " + ex.getMessage(), ex);
        }
    }
    
    public boolean delete(int id) {
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM exams WHERE exam_id = ?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    public boolean updateStatus(int id, String status) {
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE exams SET status = ? WHERE exam_id = ?")) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Exam-Class assignment
    public List<Integer> getExamClasses(int examId) {
        List<Integer> list = new ArrayList<>();
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT class_id FROM exam_classes WHERE exam_id = ?")) {
            ps.setInt(1, examId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(rs.getInt("class_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    public void saveExamClasses(int examId, List<Integer> classIds) {
        // Xóa cũ
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM exam_classes WHERE exam_id = ?")) {
            ps.setInt(1, examId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        // Thêm mới
        if (classIds == null || classIds.isEmpty()) return;
        String sql = "INSERT INTO exam_classes (exam_id, class_id) VALUES (?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int classId : classIds) {
                ps.setInt(1, examId);
                ps.setInt(2, classId);
                ps.addBatch();
            }
            ps.executeBatch();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    // Exam-Question assignment
    public List<Integer> getExamQuestionIds(int examId) {
        List<Integer> ids = new ArrayList<>();
        String sql = "SELECT question_id FROM exam_questions WHERE exam_id = ? ORDER BY question_order";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                ids.add(rs.getInt("question_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ids;
    }
    
    public void saveExamQuestions(int examId, List<Integer> questionIds) {
        // Delete old
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM exam_questions WHERE exam_id = ?")) {
            ps.setInt(1, examId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        if (questionIds == null || questionIds.isEmpty()) return;
        
        // Insert new
        String sql = "INSERT INTO exam_questions (exam_id, question_id, question_order) VALUES (?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int order = 1;
            for (int qId : questionIds) {
                ps.setInt(1, examId);
                ps.setInt(2, qId);
                ps.setInt(3, order++);
                ps.addBatch();
            }
            ps.executeBatch();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    /**
     * Lấy danh sách kỳ thi cho sinh viên theo lớp
     */
    public List<Exam> getExamsForStudent(int classId) {
        List<Exam> list = new ArrayList<>();
        String sql = """
            SELECT e.*, s.subject_name,
                (SELECT COUNT(*) FROM exam_classes WHERE exam_id = e.exam_id) as student_count,
                (SELECT COUNT(*) FROM results WHERE exam_id = e.exam_id) as attempt_count
            FROM exams e
            LEFT JOIN subjects s ON e.subject_id = s.subject_id
            JOIN exam_classes ec ON e.exam_id = ec.exam_id
            WHERE ec.class_id = ? AND e.status = 'PUBLISHED'
            ORDER BY e.start_time DESC
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, classId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapExam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    private Exam mapExam(ResultSet rs) throws SQLException {
        Exam e = new Exam();
        e.setExamId(rs.getInt("exam_id"));
        e.setExamCode(rs.getString("exam_code"));
        e.setTitle(rs.getString("title"));
        e.setSubjectId(rs.getInt("subject_id"));
        try { e.setDescription(rs.getString("description")); } catch (SQLException ex) {}
        try { e.setInstructions(rs.getString("instructions")); } catch (SQLException ex) {}
        e.setDuration(rs.getInt("duration"));
        e.setTotalQuestions(rs.getInt("total_questions"));
        e.setTotalPoints(rs.getFloat("total_points"));
        e.setPassScore(rs.getFloat("pass_score"));
        e.setMaxAttempts(rs.getInt("max_attempts"));
        e.setStartTime(rs.getTimestamp("start_time"));
        e.setEndTime(rs.getTimestamp("end_time"));
        e.setShuffleQuestions(rs.getBoolean("is_shuffle_questions"));
        e.setShuffleAnswers(rs.getBoolean("is_shuffle_answers"));
        e.setShowResultImmediately(rs.getBoolean("show_result_immediately"));
        e.setShowCorrectAnswers(rs.getBoolean("show_correct_answers"));
        e.setAllowReview(rs.getBoolean("allow_review"));
        e.setStatus(rs.getString("status"));
        e.setCreatedAt(rs.getTimestamp("created_at"));
        e.setSubjectName(rs.getString("subject_name"));
        try { e.setPassword(rs.getString("password")); } catch (Exception ex) {}
        try { e.setStudentCount(rs.getInt("student_count")); } catch (Exception ex) {}
        try { e.setAttemptCount(rs.getInt("attempt_count")); } catch (Exception ex) {}
        return e;
    }
}
