package com.exam.dao;

import com.exam.model.StudentAnswer;
import com.exam.utils.DBContext;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class StudentAnswerDAO {
    
    public StudentAnswerDAO() {
        createTableIfNotExists();
    }
    
    private void createTableIfNotExists() {
        String sql = """
            CREATE TABLE IF NOT EXISTS student_answers (
                detail_id INT PRIMARY KEY AUTO_INCREMENT,
                result_id INT NOT NULL,
                question_id INT NOT NULL,
                answer_id INT, -- Nullable if text answer
                text_answer TEXT,
                FOREIGN KEY (result_id) REFERENCES results(result_id) ON DELETE CASCADE,
                FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE
            )
        """;
        try (Connection conn = DBContext.getConnection();
             Statement stmt = conn.createStatement()) {
            stmt.execute(sql);
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    // Lưu một đáp án (dùng cho AJAX auto-save hoặc submit)
    // Với câu hỏi Single Choice, nếu đã có đáp án cho câu đó trong result này thì update
    // Với Multiple Choice, có thể có nhiều dòng cho 1 questionId -> xử lý logic ở Service/Servlet
    // Ở đây ta làm hàm saveOrUpdate cho Single Choice trước.
    
    // Xóa hết đáp án cũ của câu hỏi đó trong lượt thi này (để lưu cái mới)
    public void deleteAnswers(int resultId, int questionId) {
        String sql = "DELETE FROM student_answers WHERE result_id = ? AND question_id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            ps.setInt(2, questionId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    // Thêm đáp án mới
    public void addAnswer(StudentAnswer sa) {
        String sql = "INSERT INTO student_answers (result_id, question_id, answer_id, text_answer) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, sa.getResultId());
            ps.setInt(2, sa.getQuestionId());
            if (sa.getAnswerId() > 0) {
                ps.setInt(3, sa.getAnswerId());
            } else {
                ps.setNull(3, Types.INTEGER);
            }
            ps.setString(4, sa.getTextAnswer());
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    // Lấy tất cả đáp án của lượt thi này để hiển thị lại (Resume)
    public Map<Integer, List<Integer>> getStudentAnswers(int resultId) {
        Map<Integer, List<Integer>> map = new HashMap<>(); // QuestionID -> List<AnswerID>
        
        String sql = "SELECT question_id, answer_id FROM student_answers WHERE result_id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int qId = rs.getInt("question_id");
                int aId = rs.getInt("answer_id");
                
                if (aId > 0) {
                    map.computeIfAbsent(qId, k -> new ArrayList<>()).add(aId);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }
    
    // Khởi tạo câu hỏi cho bài thi (Lấy ngẫu nhiên từ Subject)
    // Lưu ý: Đây là cách đơn giản lấy ngẫu nhiên. Thực tế có thể phức tạp hơn.
    public void initExamQuestions(int resultId, int subjectId, int limit) {
        String sql = """
            INSERT INTO student_answers (result_id, question_id)
            SELECT ?, question_id
            FROM questions
            WHERE subject_id = ? AND status = 'ACTIVE'
            ORDER BY RAND()
            LIMIT ?
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            ps.setInt(2, subjectId);
            ps.setInt(3, limit);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    /**
     * Khởi tạo câu hỏi cho bài thi từ bảng exam_questions (câu hỏi đã được admin chọn sẵn)
     * Sử dụng khi đề thi có câu hỏi được chọn thủ công
     */
    public void initFromExamQuestions(int resultId, int examId, boolean shuffle) {
        String sql;
        if (shuffle) {
            sql = """
                INSERT INTO student_answers (result_id, question_id)
                SELECT ?, eq.question_id
                FROM exam_questions eq
                WHERE eq.exam_id = ?
                ORDER BY RAND()
            """;
        } else {
            sql = """
                INSERT INTO student_answers (result_id, question_id)
                SELECT ?, eq.question_id
                FROM exam_questions eq
                WHERE eq.exam_id = ?
                ORDER BY eq.id ASC
            """;
        }
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            ps.setInt(2, examId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    /**
     * Kiểm tra xem đề thi có câu hỏi được chọn sẵn trong exam_questions không
     */
    public boolean hasExamQuestions(int examId) {
        String sql = "SELECT COUNT(*) FROM exam_questions WHERE exam_id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Lấy danh sách câu hỏi và đáp án đã chọn (Joined)
    // Trả về List Question kèm theo Answer đã chọn (xử lý ở tầng service/servlet để map vào object)
    // Ở đây ta chỉ lấy danh sách QuestionID theo thứ tự đã insert
    public List<Integer> getQuestionIdsForResult(int resultId) {
        List<Integer> list = new ArrayList<>();
        String sql = "SELECT question_id FROM student_answers WHERE result_id = ? ORDER BY detail_id ASC";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(rs.getInt("question_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
