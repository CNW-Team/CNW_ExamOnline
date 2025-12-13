package com.exam.model;

public class Exam {
    private int examId;
    private String examCode;
    private String title;
    private int duration; // Phút
    private String status;

    public Exam() {}

    public Exam(int examId, String examCode, String title, int duration, String status) {
        this.examId = examId;
        this.examCode = examCode;
        this.title = title;
        this.duration = duration;
        this.status = status;
    }

    // Getter & Setter...
    public int getExamId() { return examId; }
    public void setExamId(int examId) { this.examId = examId; }
    public String getExamCode() { return examCode; }
    public void setExamCode(String examCode) { this.examCode = examCode; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public int getDuration() { return duration; }
    public void setDuration(int duration) { this.duration = duration; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}