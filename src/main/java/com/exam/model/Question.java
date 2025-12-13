package com.exam.model;

import java.util.List;

public class Question {
    private int questionId;
    private int subjectId;
    private String content;
    private String level;
    private List<Answer> answers; // Một câu hỏi có list các đáp án

    public Question() {}
    
    // Constructor
    public Question(int questionId, int subjectId, String content, String level) {
        this.questionId = questionId;
        this.subjectId = subjectId;
        this.content = content;
        this.level = level;
    }

    // Getter & Setter
    public int getQuestionId() { return questionId; }
    public void setQuestionId(int questionId) { this.questionId = questionId; }
    public int getSubjectId() { return subjectId; }
    public void setSubjectId(int subjectId) { this.subjectId = subjectId; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getLevel() { return level; }
    public void setLevel(String level) { this.level = level; }
    
    public List<Answer> getAnswers() { return answers; }
    public void setAnswers(List<Answer> answers) { this.answers = answers; }
}