package com.exam.model;

public class StudentAnswer {
    private int detailId;
    private int resultId;
    private int questionId;
    private int answerId; // Nullable if text answer
    private String textAnswer; // For fill-in-blank or essay
    
    public StudentAnswer() {}

    public StudentAnswer(int resultId, int questionId, int answerId) {
        this.resultId = resultId;
        this.questionId = questionId;
        this.answerId = answerId;
    }

    public int getDetailId() { return detailId; }
    public void setDetailId(int detailId) { this.detailId = detailId; }

    public int getResultId() { return resultId; }
    public void setResultId(int resultId) { this.resultId = resultId; }

    public int getQuestionId() { return questionId; }
    public void setQuestionId(int questionId) { this.questionId = questionId; }

    public int getAnswerId() { return answerId; }
    public void setAnswerId(int answerId) { this.answerId = answerId; }

    public String getTextAnswer() { return textAnswer; }
    public void setTextAnswer(String textAnswer) { this.textAnswer = textAnswer; }
}
