package com.exam.dao;

import com.exam.model.Answer;
import com.exam.model.Question;
import com.exam.utils.DBContext;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class QuestionDAO {

    // 1. Lấy tất cả câu hỏi
    public List<Question> getAllQuestions() {
        List<Question> list = new ArrayList<>();
        // Join với bảng subjects để lấy tên môn học cho đẹp
        String sql = "SELECT q.*, s.subject_name FROM questions q " +
                     "JOIN subjects s ON q.subject_id = s.subject_id ORDER BY q.question_id DESC";
        
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Question q = new Question();
                q.setQuestionId(rs.getInt("question_id"));
                q.setContent(rs.getString("content"));
                q.setLevel(rs.getString("level"));
                // Lưu tạm tên môn học vào biến subjectId (hoặc tạo DTO riêng, nhưng để vầy cho nhanh)
                q.setSubjectId(rs.getInt("subject_id")); 
                
                list.add(q);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 2. Thêm câu hỏi mới và 4 đáp án (QUAN TRỌNG)
    public boolean addQuestion(Question q, List<Answer> answers) {
        String sqlQ = "INSERT INTO questions(subject_id, content, level, question_type) VALUES (?, ?, ?, 'SINGLE')";
        String sqlA = "INSERT INTO answers(question_id, content, is_correct) VALUES (?, ?, ?)";
        
        Connection conn = null;
        PreparedStatement psQ = null;
        PreparedStatement psA = null;
        
        try {
            conn = DBContext.getConnection();
            conn.setAutoCommit(false); // Bắt đầu Transaction (để lưu đồng thời cả câu hỏi và đáp án)

            // Bước 1: Lưu câu hỏi
            psQ = conn.prepareStatement(sqlQ, Statement.RETURN_GENERATED_KEYS); // Cần lấy ID vừa tạo
            psQ.setInt(1, q.getSubjectId());
            psQ.setString(2, q.getContent());
            psQ.setString(3, q.getLevel());
            psQ.executeUpdate();

            // Lấy ID của câu hỏi vừa tạo
            ResultSet rs = psQ.getGeneratedKeys();
            int questionId = 0;
            if (rs.next()) {
                questionId = rs.getInt(1);
            }

            // Bước 2: Lưu 4 đáp án
            psA = conn.prepareStatement(sqlA);
            for (Answer ans : answers) {
                psA