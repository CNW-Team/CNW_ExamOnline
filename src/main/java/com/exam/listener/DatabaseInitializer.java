package com.exam.listener;

import com.exam.utils.DBContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.sql.Statement;

/**
 * Listener to automatically check and update database schema on startup.
 * Ensures that missing columns (description, instructions) are added if they don't exist.
 */
@WebListener
public class DatabaseInitializer implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("Checking database schema...");
        try (Connection conn = DBContext.getConnection()) {
            if (conn == null) {
                System.err.println("Could not establish database connection during initialization.");
                return;
            }
            
            DatabaseMetaData meta = conn.getMetaData();
            Statement stmt = conn.createStatement();

            // 1. Fix 'subjects' table
            if (!columnExists(meta, "subjects", "description")) {
                System.out.println("Adding 'description' column to 'subjects' table...");
                stmt.executeUpdate("ALTER TABLE subjects ADD COLUMN description TEXT");
            } else {
                System.out.println("'subjects.description' column already exists.");
            }

            // 2. Fix 'exams' table
            if (!columnExists(meta, "exams", "description")) {
                System.out.println("Adding 'description' column to 'exams' table...");
                stmt.executeUpdate("ALTER TABLE exams ADD COLUMN description TEXT");
            }
            if (!columnExists(meta, "exams", "instructions")) {
                System.out.println("Adding 'instructions' column to 'exams' table...");
                stmt.executeUpdate("ALTER TABLE exams ADD COLUMN instructions TEXT");
            }

            // 3. Create 'student_answers' table if not exists
             stmt.executeUpdate("""
                CREATE TABLE IF NOT EXISTS student_answers (
                    detail_id INT PRIMARY KEY AUTO_INCREMENT,
                    result_id INT NOT NULL,
                    question_id INT NOT NULL,
                    answer_id INT,
                    text_answer TEXT,
                    FOREIGN KEY (result_id) REFERENCES results(result_id) ON DELETE CASCADE,
                    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE
                )
            """);

            System.out.println("Database schema check completed successfully.");

        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("Database schema check failed: " + e.getMessage());
        }
    }

    private boolean columnExists(DatabaseMetaData meta, String tableName, String columnName) throws Exception {
        try (ResultSet rs = meta.getColumns(null, null, tableName, columnName)) {
            return rs.next();
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {}
}
