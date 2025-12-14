package com.exam.dao;

import com.exam.model.Question;
import com.exam.model.Answer;
import com.exam.utils.DBContext;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class QuestionDAO {

    public List<Answer> getAnswersByQuestionId(int questionId) {
        List<Answer> list = new ArrayList<>();
        String sql = "SELECT * FROM answers WHERE question_id = ? ORDER BY answer_order ASC";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, questionId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Answer a = new Answer();
                a.setAnswerId(rs.getInt("answer_id"));
                a.setQuestionId(rs.getInt("question_id"));
                a.setContent(rs.getString("content"));
                a.setCorrect(rs.getBoolean("is_correct"));
                a.setAnswerOrder(rs.getInt("answer_order"));
                list.add(a);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Question> getAllQuestions() {
        List<Question> list = new ArrayList<>();
        String sql = """
                    SELECT q.*, s.subject_name, g.title as group_title
                    FROM questions q
                    JOIN subjects s ON q.subject_id = s.subject_id
                    LEFT JOIN question_groups g ON q.group_id = g.group_id
                    ORDER BY q.created_at DESC
                """;
        try (Connection conn = DBContext.getConnection();
                Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapQuestion(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Question> getQuestionsBySubject(int subjectId) {
        List<Question> list = new ArrayList<>();
        String sql = """
                    SELECT q.*, s.subject_name, g.title as group_title
                    FROM questions q
                    JOIN subjects s ON q.subject_id = s.subject_id
                    LEFT JOIN question_groups g ON q.group_id = g.group_id
                    WHERE q.subject_id = ?
                    ORDER BY q.created_at DESC
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, subjectId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapQuestion(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Question> getQuestionsByGroupId(int groupId) {
        List<Question> list = new ArrayList<>();
        String sql = """
                    SELECT q.*, s.subject_name, g.title as group_title
                    FROM questions q
                    JOIN subjects s ON q.subject_id = s.subject_id
                    LEFT JOIN question_groups g ON q.group_id = g.group_id
                    WHERE q.group_id = ?
                    ORDER BY q.created_at ASC
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, groupId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapQuestion(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Question> searchQuestions(String keyword, Integer subjectId, String level, String status) {
        List<Question> list = new ArrayList<>();
        StringBuilder whereClause = new StringBuilder(" WHERE 1=1");

        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.isEmpty()) {
            whereClause.append(" AND (q.content LIKE ? OR q.tags LIKE ?)");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }
        if (subjectId != null && subjectId > 0) {
            whereClause.append(" AND q.subject_id = ?");
            params.add(subjectId);
        }
        if (level != null && !level.isEmpty()) {
            whereClause.append(" AND q.level = ?");
            params.add(level);
        }
        if (status != null && !status.isEmpty()) {
            whereClause.append(" AND q.status = ?");
            params.add(status);
        }

        // Use a JOIN to get group title if possible, or just select valid columns
        // Adjusted Query:
        String fullSql = "SELECT q.*, s.subject_name, g.title as group_title " +
                "FROM questions q " +
                "JOIN subjects s ON q.subject_id = s.subject_id " +
                "LEFT JOIN question_groups g ON q.group_id = g.group_id " +
                whereClause.toString() + // Append the dynamically built WHERE clause
                " ORDER BY q.created_at DESC";

        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(fullSql)) { // Use fullSql here
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapQuestion(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Question getById(int id) {
        String sql = """
                    SELECT q.*, s.subject_name, g.title as group_title
                    FROM questions q
                    JOIN subjects s ON q.subject_id = s.subject_id
                    LEFT JOIN question_groups g ON q.group_id = g.group_id
                    WHERE q.question_id = ?
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Question q = mapQuestion(rs);
                q.setAnswers(getAnswersByQuestion(id));
                return q;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public int create(Question q) {
        String sql = """
                    INSERT INTO questions (subject_id, group_id, content, question_type, level,
                        media_url, media_type, explanation, tags, points, status, created_by)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, q.getSubjectId());
            if (q.getGroupId() != null)
                ps.setInt(2, q.getGroupId());
            else
                ps.setNull(2, Types.INTEGER);
            ps.setString(3, q.getContent());
            ps.setString(4, q.getQuestionType() != null ? q.getQuestionType() : "SINGLE");
            ps.setString(5, q.getLevel() != null ? q.getLevel() : "MEDIUM");
            ps.setString(6, q.getMediaUrl());
            ps.setString(7, q.getMediaType());
            ps.setString(8, q.getExplanation());
            ps.setString(9, q.getTags());
            ps.setDouble(10, q.getPoints() > 0 ? q.getPoints() : 1.0);
            ps.setString(11, q.getStatus() != null ? q.getStatus() : "ACTIVE");
            ps.setInt(12, q.getCreatedBy());

            ps.executeUpdate();
            ResultSet rs = ps.getGeneratedKeys();
            if (rs.next())
                return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("SQL Error: " + e.getMessage(), e);
        }
        return 0;
    }

    public boolean update(Question q) {
        String sql = """
                    UPDATE questions SET subject_id=?, group_id=?, content=?, question_type=?,
                        level=?, media_url=?, media_type=?, explanation=?, tags=?, points=?, status=?
                    WHERE question_id=?
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, q.getSubjectId());
            if (q.getGroupId() != null)
                ps.setInt(2, q.getGroupId());
            else
                ps.setNull(2, Types.INTEGER);
            ps.setString(3, q.getContent());
            ps.setString(4, q.getQuestionType());
            ps.setString(5, q.getLevel());
            ps.setString(6, q.getMediaUrl());
            ps.setString(7, q.getMediaType());
            ps.setString(8, q.getExplanation());
            ps.setString(9, q.getTags());
            ps.setDouble(10, q.getPoints());
            ps.setString(11, q.getStatus());
            ps.setInt(12, q.getQuestionId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement("DELETE FROM questions WHERE question_id = ?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Answer methods
    public List<Answer> getAnswersByQuestion(int questionId) {
        List<Answer> list = new ArrayList<>();
        String sql = "SELECT * FROM answers WHERE question_id = ? ORDER BY answer_order";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, questionId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Answer a = new Answer();
                a.setAnswerId(rs.getInt("answer_id"));
                a.setQuestionId(rs.getInt("question_id"));
                a.setContent(rs.getString("content"));
                a.setContentType(rs.getString("content_type"));
                a.setCorrect(rs.getBoolean("is_correct"));
                a.setAnswerOrder(rs.getInt("answer_order"));
                list.add(a);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public void saveAnswers(int questionId, List<Answer> answers) {
        // Xóa đáp án cũ
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement("DELETE FROM answers WHERE question_id = ?")) {
            ps.setInt(1, questionId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }

        // Thêm đáp án mới
        String sql = "INSERT INTO answers (question_id, content, content_type, is_correct, answer_order) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < answers.size(); i++) {
                Answer a = answers.get(i);
                ps.setInt(1, questionId);
                ps.setString(2, a.getContent());
                ps.setString(3, a.getContentType() != null ? a.getContentType() : "TEXT");
                ps.setBoolean(4, a.isCorrect());
                ps.setInt(5, i);
                ps.addBatch();
            }
            ps.executeBatch();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public List<Question> getQuestionsByExamId(int examId) {
        List<Question> list = new ArrayList<>();
        String sql = """
                    SELECT q.*, s.subject_name, g.title as group_title
                    FROM questions q
                    JOIN exam_questions eq ON q.question_id = eq.question_id
                    JOIN subjects s ON q.subject_id = s.subject_id
                    LEFT JOIN question_groups g ON q.group_id = g.group_id
                    WHERE eq.exam_id = ?
                """;
        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Question q = mapQuestion(rs);
                q.setAnswers(getAnswersByQuestionId(q.getQuestionId()));
                list.add(q);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Question> getQuestionsByIds(List<Integer> ids) {
        List<Question> list = new ArrayList<>();
        if (ids == null || ids.isEmpty())
            return list;

        StringBuilder sql = new StringBuilder("""
                    SELECT q.*, s.subject_name, g.title as group_title
                    FROM questions q
                    LEFT JOIN subjects s ON q.subject_id = s.subject_id
                    LEFT JOIN question_groups g ON q.group_id = g.group_id
                    WHERE q.question_id IN (
                """);

        for (int i = 0; i < ids.size(); i++) {
            sql.append(i == 0 ? "?" : ", ?");
        }
        sql.append(")");

        try (Connection conn = DBContext.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < ids.size(); i++) {
                ps.setInt(i + 1, ids.get(i));
            }
            ResultSet rs = ps.executeQuery();

            // Map để sort lại theo đúng order của ids truyền vào (vì SQL IN ko giữ order)
            Map<Integer, Question> qMap = new HashMap<>();
            while (rs.next()) {
                Question q = mapQuestion(rs);
                q.setAnswers(getAnswersByQuestionId(q.getQuestionId())); // Lấy luôn answers
                qMap.put(q.getQuestionId(), q);
            }

            // Reorder
            for (Integer id : ids) {
                if (qMap.containsKey(id)) {
                    list.add(qMap.get(id));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private Question mapQuestion(ResultSet rs) throws SQLException {
        Question q = new Question();
        q.setQuestionId(rs.getInt("question_id"));
        q.setSubjectId(rs.getInt("subject_id"));
        q.setContent(rs.getString("content"));
        q.setQuestionType(rs.getString("question_type"));
        q.setLevel(rs.getString("level"));
        q.setMediaUrl(rs.getString("media_url"));
        q.setMediaType(rs.getString("media_type"));
        q.setExplanation(rs.getString("explanation"));
        q.setTags(rs.getString("tags"));
        q.setPoints(rs.getDouble("points"));
        q.setUsageCount(rs.getInt("usage_count"));
        q.setStatus(rs.getString("status"));
        q.setCreatedBy(rs.getInt("created_by")); // Added this line
        q.setCreatedAt(rs.getTimestamp("created_at"));
        q.setSubjectName(rs.getString("subject_name"));

        // Map group_id and group_title
        int groupId = rs.getInt("group_id");
        if (!rs.wasNull()) {
            q.setGroupId(groupId);
            try {
                q.setGroupTitle(rs.getString("group_title"));
            } catch (SQLException e) {
                // Ignore if column doesn't exist in RS (e.g., if LEFT JOIN didn't find a match)
            }
        }

        return q;
    }
}
