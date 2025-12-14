package com.exam.model;

import java.sql.Timestamp;

/**
 * Model cho lớp học theo schema
 */
public class Classes {
    private int classId;
    private String classCode;
    private String className;
    private String department;
    private Integer courseYear;
    private String status;
    private Timestamp createdAt;

    // Thống kê (không lưu DB)
    private int studentCount;

    public Classes() {
    }

    public Classes(int classId, String classCode, String className, String department, Integer courseYear,
            String status) {
        this.classId = classId;
        this.classCode = classCode;
        this.className = className;
        this.department = department;
        this.courseYear = courseYear;
        this.status = status;
    }

    // Getters & Setters
    public int getClassId() {
        return classId;
    }

    public void setClassId(int classId) {
        this.classId = classId;
    }

    public String getClassCode() {
        return classCode;
    }

    public void setClassCode(String classCode) {
        this.classCode = classCode;
    }

    public String getClassName() {
        return className;
    }

    public void setClassName(String className) {
        this.className = className;
    }

    public String getDepartment() {
        return department;
    }

    public void setDepartment(String department) {
        this.department = department;
    }

    public Integer getCourseYear() {
        return courseYear;
    }

    public void setCourseYear(Integer courseYear) {
        this.courseYear = courseYear;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public int getStudentCount() {
        return studentCount;
    }

    public void setStudentCount(int studentCount) {
        this.studentCount = studentCount;
    }
}
