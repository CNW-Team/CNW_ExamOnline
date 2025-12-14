package com.exam.utils;

import java.sql.Connection;
import java.sql.Statement;
import java.sql.SQLException;

public class DBMigration {
    public static void main(String[] args) {
        migrate();
    }

    public static void migrate() {
        System.out.println("Starting DB Migration...");
        
        // Create question_groups table if not exists
        String createQuestionGroupsTable = """
            CREATE TABLE IF NOT EXISTS question_groups (
                group_id INT PRIMARY KEY AUTO_INCREMENT,
                subject_id INT NOT NULL,
                title VARCHAR(255) NOT NULL,
                content_text TEXT,
                media_type ENUM('IMAGE','AUDIO','NONE') DEFAULT 'NONE',
                media_url VARCHAR(500),
                level ENUM('EASY','MEDIUM','HARD') DEFAULT 'MEDIUM',
                created_by INT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
            )
        """;

        // Add missing columns to questions table
        String[] questionsAlterStatements = {
            "ALTER TABLE questions MODIFY COLUMN correct_answer VARCHAR(255) DEFAULT ''",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS group_id INT DEFAULT NULL",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS question_type ENUM('SINGLE','MULTI','FILL_IN') DEFAULT 'SINGLE'",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS media_url VARCHAR(500) DEFAULT NULL",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS media_type ENUM('IMAGE','AUDIO','NONE') DEFAULT 'NONE'",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS explanation TEXT DEFAULT NULL",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS tags VARCHAR(255) DEFAULT NULL",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS points FLOAT DEFAULT 1",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS usage_count INT DEFAULT 0",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS status ENUM('ACTIVE','INACTIVE') DEFAULT 'ACTIVE'",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS created_by INT DEFAULT NULL",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP",
            "ALTER TABLE questions ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
        };

        try (Connection conn = DBContext.getConnection();
             Statement stmt = conn.createStatement()) {
            
            // Create question_groups table
            try {
                stmt.executeUpdate(createQuestionGroupsTable);
                System.out.println("OK: question_groups table ready.");
            } catch (SQLException e) {
                System.out.println("question_groups: " + e.getMessage());
            }
             
            // Alter questions table
            for (String sql : questionsAlterStatements) {
                try {
                    stmt.executeUpdate(sql);
                    System.out.println("OK: " + sql.substring(0, Math.min(sql.length(), 60)) + "...");
                } catch (SQLException e) {
                    if (e.getMessage().contains("Duplicate")) {
                        System.out.println("Skip (exists): " + sql.substring(0, Math.min(sql.length(), 50)));
                    } else {
                        System.out.println("Error: " + e.getMessage());
                    }
                }
            }

            // Add FK for questions.group_id if not exists
            try {
                stmt.executeUpdate("ALTER TABLE questions ADD CONSTRAINT fk_questions_groups FOREIGN KEY (group_id) REFERENCES question_groups(group_id) ON DELETE SET NULL");
                System.out.println("OK: Added FK for group_id");
            } catch (SQLException e) {
                if (e.getMessage().contains("Duplicate") || e.getMessage().contains("fk_questions_groups")) {
                     System.out.println("Skip: FK already exists.");
                } else {
                    System.out.println("FK Error: " + e.getMessage());
                }
            }
            
            // Add password column to exams table
            try {
                stmt.executeUpdate("ALTER TABLE exams ADD COLUMN IF NOT EXISTS password VARCHAR(100) DEFAULT NULL");
                System.out.println("OK: Added password column to exams");
            } catch (SQLException e) {
                if (e.getMessage().contains("Duplicate")) {
                    System.out.println("Skip: exams.password already exists.");
                } else {
                    System.out.println("Error: " + e.getMessage());
                }
            }
            
            // Create exam_questions table
            try {
                stmt.executeUpdate("""
                    CREATE TABLE IF NOT EXISTS exam_questions (
                        exam_id INT NOT NULL,
                        question_id INT NOT NULL,
                        question_order INT DEFAULT 0,
                        points FLOAT DEFAULT 1,
                        PRIMARY KEY (exam_id, question_id),
                        FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE,
                        FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE
                    )
                """);
                System.out.println("OK: exam_questions table ready");
            } catch (SQLException e) {
                System.out.println("exam_questions: " + e.getMessage());
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        System.out.println("Migration finished.");
    }
}
