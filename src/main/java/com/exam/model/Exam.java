package com.exam.model;

import java.sql.Timestamp;

public class Exam {
    private int examId;
    private String examCode;
    private String title;
    private int subjectId;
    private String description;
    private String instructions;
    private int duration; // phút
    private int totalQuestions;
    private float totalPoints;
    private float passScore;
    private int maxAttempts;
    private String password; // mật khẩu phòng thi
    private Timestamp startTime;
    private Timestamp endTime;
    private boolean shuffleQuestions;
    private boolean shuffleAnswers;
    private boolean showResultImmediately;
    private boolean showCorrectAnswers;
    private boolean allowReview;
    private String status; // DRAFT, PUBLISHED, CLOSED
    private int createdBy;
    private Timestamp createdAt;
    private Timestamp updatedAt;
    
    // Transient fields
    private String subjectName;
    private int studentCount; // số lượng SV được phân quyền
    private int attemptCount; // số lượt đã thi
    private String examStatus; // OPEN, UPCOMING, CLOSED (calculated)
    
    // Getters and Setters
    public int getExamId() { return examId; }
    public void setExamId(int examId) { this.examId = examId; }
    
    public String getExamCode() { return examCode; }
    public void setExamCode(String examCode) { this.examCode = examCode; }
    
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    
    public int getSubjectId() { return subjectId; }
    public void setSubjectId(int subjectId) { this.subjectId = subjectId; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getInstructions() { return instructions; }
    public void setInstructions(String instructions) { this.instructions = instructions; }
    
    public int getDuration() { return duration; }
    public void setDuration(int duration) { this.duration = duration; }
    
    public int getTotalQuestions() { return totalQuestions; }
    public void setTotalQuestions(int totalQuestions) { this.totalQuestions = totalQuestions; }
    
    public float getTotalPoints() { return totalPoints; }
    public void setTotalPoints(float totalPoints) { this.totalPoints = totalPoints; }
    
    public float getPassScore() { return passScore; }
    public void setPassScore(float passScore) { this.passScore = passScore; }
    
    public int getMaxAttempts() { return maxAttempts; }
    public void setMaxAttempts(int maxAttempts) { this.maxAttempts = maxAttempts; }
    
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    
    public Timestamp getStartTime() { return startTime; }
    public void setStartTime(Timestamp startTime) { this.startTime = startTime; }
    
    public Timestamp getEndTime() { return endTime; }
    public void setEndTime(Timestamp endTime) { this.endTime = endTime; }
    
    public boolean isShuffleQuestions() { return shuffleQuestions; }
    public void setShuffleQuestions(boolean shuffleQuestions) { this.shuffleQuestions = shuffleQuestions; }
    
    public boolean isShuffleAnswers() { return shuffleAnswers; }
    public void setShuffleAnswers(boolean shuffleAnswers) { this.shuffleAnswers = shuffleAnswers; }
    
    public boolean isShowResultImmediately() { return showResultImmediately; }
    public void setShowResultImmediately(boolean showResultImmediately) { this.showResultImmediately = showResultImmediately; }
    
    public boolean isShowCorrectAnswers() { return showCorrectAnswers; }
    public void setShowCorrectAnswers(boolean showCorrectAnswers) { this.showCorrectAnswers = showCorrectAnswers; }
    
    public boolean isAllowReview() { return allowReview; }
    public void setAllowReview(boolean allowReview) { this.allowReview = allowReview; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public int getCreatedBy() { return createdBy; }
    public void setCreatedBy(int createdBy) { this.createdBy = createdBy; }
    
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    
    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
    
    public String getSubjectName() { return subjectName; }
    public void setSubjectName(String subjectName) { this.subjectName = subjectName; }
    
    public int getStudentCount() { return studentCount; }
    public void setStudentCount(int studentCount) { this.studentCount = studentCount; }
    
    public int getAttemptCount() { return attemptCount; }
    public void setAttemptCount(int attemptCount) { this.attemptCount = attemptCount; }
    
    public String getExamStatus() { return examStatus; }
    public void setExamStatus(String examStatus) { this.examStatus = examStatus; }
}