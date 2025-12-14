package com.exam.dao;

import com.exam.model.QuestionGroup;
import com.exam.utils.DBContext;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class QuestionGroupDAO {

    public List<QuestionGroup> getAllGroups() {
        List<QuestionGroup> list = new ArrayList<>();
        String sql = """
            SELECT g.*, s.subject_name,
                   (SELECT COUNT(*) FROM questions q WHERE q.group_id = g.group_id AND q.status = 'ACTIVE') as question_count
            FROM question_groups g
            JOIN subjects s ON g.subject_id = s.subject_id
            ORDER BY g.created_at DESC
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapGroup(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<QuestionGroup> getGroupsBySubject(int subjectId) {
        List<QuestionGroup> list = new ArrayList<>();
        String sql = """
            SELECT g.*, s.subject_name,
                   (SELECT COUNT(*) FROM questions q WHERE q.group_id = g.group_id AND q.status = 'ACTIVE') as question_count
            FROM question_groups g
            JOIN subjects s ON g.subject_id = s.subject_id
            WHERE g.subject_id = ?
            ORDER BY g.created_at DESC
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, subjectId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapGroup(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public QuestionGroup getById(int id) {
        String sql = """
            SELECT g.*, s.subject_name,
                   (SELECT COUNT(*) FROM questions q WHERE q.group_id = g.group_id AND q.status = 'ACTIVE') as question_count
            FROM question_groups g
            JOIN subjects s ON g.subject_id = s.subject_id
            WHERE g.group_id = ?
        """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapGroup(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public int create(QuestionGroup g) {
        String sql = "INSERT INTO question_groups (subject_id, title, content_text, created_by) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, g.getSubjectId());
            ps.setString(2, g.getTitle());
            ps.setString(3, g.getContentText());
            ps.setInt(4, g.getCreatedBy());
            
            ps.executeUpdate();
            ResultSet rs = ps.getGeneratedKeys();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    public boolean update(QuestionGroup g) {
        String sql = "UPDATE question_groups SET title = ?, content_text = ? WHERE group_id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, g.getTitle());
            ps.setString(2, g.getContentText());
            ps.setInt(3, g.getGroupId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        // Warning: This implies cascading delete of questions or setting NULL depending on DB config.
        // Based on provided SQL schema: ON DELETE CASCADE
        String sql = "DELETE FROM question_groups WHERE group_id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private QuestionGroup mapGroup(ResultSet rs) throws SQLException {
        QuestionGroup g = new QuestionGroup();
        g.setGroupId(rs.getInt("group_id"));
        g.setSubjectId(rs.getInt("subject_id"));
        g.setTitle(rs.getString("title"));
        g.setContentText(rs.getString("content_text"));
        g.setCreatedBy(rs.getInt("created_by"));
        g.setCreatedAt(rs.getTimestamp("created_at"));
        g.setSubjectName(rs.getString("subject_name"));
        // Extra fields mapping if they exist in result set
        try {
            g.setQuestionCount(rs.getInt("question_count"));
        } catch (SQLException e) {
            // Ignore if column not found
        }
        return g;
    }
}
