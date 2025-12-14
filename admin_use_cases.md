# Admin Use Cases - ExamOnline

## 1. Actors
*   **Admin**: System administrator responsible for managing foundation data (Subjects, Classes), Question Banks, and Exams.
*   **System**: The ExamOnline web application.

## 2. Use Case Diagram
```mermaid
graph TD
    Admin((Admin))
    
    subgraph "Foundation Data"
        UC1[Manage Subjects]
        UC2[Manage Classes]
    end
    
    subgraph "Question Bank"
        UC3[Manage Question Bank]
    end
    
    subgraph "Exam Management"
        UC4[Create Exam]
        UC5[Configure Exam]
        UC6[Publish Exam]
        UC7[View Results]
    end

    Admin --> UC1
    Admin --> UC2
    Admin --> UC3
    Admin --> UC4
    Admin --> UC5
    Admin --> UC6
    Admin --> UC7
```

## 3. High-Level Use Cases

### UC01: Manage Subjects
**Goal**: Define the subjects available for testing (e.g., Math, History).
*   **Precondition**: Admin is logged in.
*   **Main Flow**:
    1.  Admin navigates to **Manage Subjects**.
    2.  System displays list of existing subjects.
    3.  Admin selects **Add New Subject**.
    4.  Admin enters **Subject Code** (Unique) and **Subject Name**.
    5.  System validates that Code does not duplicate an existing Subject.
    6.  System saves the new Subject.
*   **Alternative Flows**:
    *   **Delete Subject**: Admin selects "Delete". System checks if any Questions are linked to this Subject.
        *   If Questions exist: System shows error "Cannot delete! Subject has X questions."
        *   If No Questions: System permanently removes the Subject.
    *   **Edit Subject**: Admin updates Name or Status. System validates Code uniqueness if changed.

### UC02: Manage Classes
**Goal**: Manage classes and user assignments.
*   **Precondition**: Admin is logged in.
*   **Main Flow**:
    1.  Admin navigates to **Manage Classes**.
    2.  System displays list of classes (Code, Name, Department).
    3.  Admin selects **Create Class**.
    4.  Admin enters **Class Code**, **Name**, **Department**, and **Course Year**.
    5.  System saves the Class.
*   **Notes**:
    *   Students are assigned to Classes via their User Profile (User table has `class_id`).
    *   Classes are used to assign eligibility for Exams.

### UC03: Manage Question Bank
**Goal**: Populate the repository of questions for Exams.
*   **Precondition**: Subjects must exist.
*   **Main Flow**:
    1.  Admin navigates to **Question Bank**.
    2.  System displays list of questions, filterable by **Subject**, **Level**, and **Status**.
    3.  Admin selects **Add Question**.
    4.  Admin inputs:
        *   **Subject**: Selects from dropdown.
        *   **Content**: HTML/Rich text question stem.
        *   **Level**: Easy/Medium/Hard.
        *   **Type**: Single Choice or Multiple Choice.
        *   **Answers**: Adds multiple options, marks correct answer(s).
    5.  System saves Question.
*   **Business Rules**:
    *   **Delete Question**: Performs a **Hard Delete** (Permanently removed). *Caution*: Do not delete questions that are used in finalized Exam Results.

### UC04: Create & Configure Exam
**Goal**: Create an exam and define its rules.
*   **Precondition**: Questions and Classes exist.
*   **Main Flow - Step 1: Definition**:
    1.  Admin navigates to **Manage Exams** -> **New Exam**.
    2.  Admin enters **Exam Code**, **Title**, and selects **Subject**.
    3.  Admin sets **Duration** (minutes) and **Max Attempts**.
    4.  (Optional) Admin sets a **Password** for the exam room.
    5.  (Optional) Admin configures **Schedule** (Start Time / End Time).

*   **Main Flow - Step 2: Settings**:
    1.  **Shuffle Questions**: Yes/No.
    2.  **Shuffle Answers**: Yes/No.
    3.  **Result Visibility**: Show result immediately after submit? Show Correct Answers?

*   **Main Flow - Step 3: Assignments**:
    1.  **Assign Questions**: Admin manually selects questions from the bank OR randomly assigns from Subject.
    2.  **Assign Classes**: Admin selects which Classes are allowed to take this exam.
    3.  System saves Exam as **DRAFT**.

### UC05: Publish Exam
**Goal**: Make the exam available to students.
*   **Precondition**: Exam is in DRAFT state.
*   **flow**:
    1.  Admin reviews Exam details.
    2.  Admin clicks **Publish**.
    3.  System updates status to **PUBLISHED**.
    4.  Exam becomes visible to students in the assigned Classes on their Dashboard.

### UC06: Monitor & View Results
**Goal**: View student performance.
*   **Main Flow**:
    1.  Admin navigates to **Exam Results**.
    2.  System lists all attempts for the exam.
    3.  Admin views:
        *   **Student Name**, **Class**.
        *   **Score**, **Status** (Pass/Fail).
        *   **Time Taken**, **Submitted At**.
    4.  Admin clicks **Details** to see the exact student answer sheet (which questions were right/wrong).

## 4. Business Rules Summary
1.  **Subject Deletion**: Restricted if questions exist.
2.  **Exam Access**: Controlled by `Class` assignment + `Start/End Time` + `Password` (optional).
3.  **Results**: Calculated immediately upon submission based on the scoring rules defined in the Exam.
