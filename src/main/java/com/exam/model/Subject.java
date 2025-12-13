package com.exam.model;

public class Subject {
    private int subjectId;
    private String subjectCode;
    private String subjectName;
    private String status;

    public Subject() {}

    public Subject(int subjectId, String subjectCode, String subjectName, String status) {
        this.subjectId = subjectId;
        this.subjectCode = subjectCode;
        this.subjectName = subjectName;
        this.status = status;
    }

    // Getter & Setter (Bắt buộc)
    public int getSubjectId() { return subjectId; }
    public void setSubjectId(int subjectId) { this.subjectId = subjectId; }
    public String getSubjectCode() { return subjectCode; }
    public void setSubjectCode(String subjectCode) { this.subjectCode = subjectCode; }
    public String getSubjectName() { return subjectName; }
    public void setSubjectName(String subjectName) { this.subjectName = subjectName; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}