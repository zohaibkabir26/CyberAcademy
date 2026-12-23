CREATE DATABASE CyberAcademyDB;
USE CyberAcademyDB;

GO
CREATE TABLE dbo.Roles(
    RoleID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(30) NOT NULL UNIQUE
);
GO

CREATE TABLE dbo.Users(
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    PasswordHash VARBINARY(32) NOT NULL,
    IsActive BIT NOT NULL DEFAULT(1),
    CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
);
GO

CREATE TABLE dbo.UserRoles(
    UserID INT NOT NULL,
    RoleID INT NOT NULL,
    CONSTRAINT PK_UserRoles PRIMARY KEY(UserID,RoleID),
    CONSTRAINT FK_UserRoles_Users FOREIGN KEY(UserID)
        REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_UserRoles_Roles FOREIGN KEY(RoleID)
        REFERENCES dbo.Roles(RoleID)
);
GO

CREATE TABLE dbo.Categories(
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(80) NOT NULL UNIQUE
);
GO

CREATE TABLE dbo.Courses(
    CourseID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NULL,
    InstructorID INT NOT NULL,
    CourseTitle NVARCHAR(150) NOT NULL,
    Description NVARCHAR(1000) NULL,
    IsPublished BIT NOT NULL DEFAULT(0),
    CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
    CONSTRAINT FK_Courses_Categories FOREIGN KEY(CategoryID)
        REFERENCES dbo.Categories(CategoryID),
    CONSTRAINT FK_Courses_Instructor FOREIGN KEY(InstructorID)
        REFERENCES dbo.Users(UserID)
);
GO

CREATE TABLE dbo.LearningPaths(
    LearningPathID INT IDENTITY(1,1) PRIMARY KEY,
    PathTitle NVARCHAR(150) NOT NULL,
    Description NVARCHAR(500) NULL
);
GO

CREATE TABLE dbo.LearningPathCourses(
    LearningPathID INT NOT NULL,
    CourseID INT NOT NULL,
    SequenceNo INT NOT NULL,
    CONSTRAINT PK_LearningPathCourses PRIMARY KEY(LearningPathID,CourseID),
    CONSTRAINT UQ_LearningPath_Sequence UNIQUE(LearningPathID,SequenceNo),
    CONSTRAINT FK_LPC_Path FOREIGN KEY(LearningPathID)
        REFERENCES dbo.LearningPaths(LearningPathID),
    CONSTRAINT FK_LPC_Course FOREIGN KEY(CourseID)
        REFERENCES dbo.Courses(CourseID)
);
GO

CREATE TABLE dbo.CourseModules(
    ModuleID INT IDENTITY(1,1) PRIMARY KEY,
    CourseID INT NOT NULL,
    ModuleTitle NVARCHAR(150) NOT NULL,
    ModuleOrder INT NOT NULL,
    CONSTRAINT FK_Modules_Courses FOREIGN KEY(CourseID)
        REFERENCES dbo.Courses(CourseID)
);
GO

CREATE TABLE dbo.Lessons(
    LessonID INT IDENTITY(1,1) PRIMARY KEY,
    ModuleID INT NOT NULL,
    LessonTitle NVARCHAR(150) NOT NULL,
    LessonContent NVARCHAR(MAX) NULL,
    LessonOrder INT NOT NULL,
    CONSTRAINT FK_Lessons_Modules FOREIGN KEY(ModuleID)
        REFERENCES dbo.CourseModules(ModuleID)
);
GO

CREATE TABLE dbo.Enrollments(
    EnrollmentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    EnrolledAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
    Status NVARCHAR(20) NOT NULL DEFAULT('Active'),
    CONSTRAINT FK_Enrollments_Student FOREIGN KEY(StudentID)
        REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_Enrollments_Course FOREIGN KEY(CourseID)
        REFERENCES dbo.Courses(CourseID),
    CONSTRAINT CK_Enrollments_Status
        CHECK(Status IN ('Active','Completed','Cancelled'))
);
GO

CREATE TABLE dbo.Quizzes(
    QuizID INT IDENTITY(1,1) PRIMARY KEY,
    CourseID INT NOT NULL,
    QuizTitle NVARCHAR(150) NOT NULL,
    TotalMarks INT NOT NULL,
    CONSTRAINT FK_Quizzes_Courses FOREIGN KEY(CourseID)
        REFERENCES dbo.Courses(CourseID),
    CONSTRAINT CK_Quizzes_TotalMarks CHECK(TotalMarks > 0)
);
GO

CREATE TABLE dbo.Questions(
    QuestionID INT IDENTITY(1,1) PRIMARY KEY,
    QuizID INT NOT NULL,
    QuestionText NVARCHAR(500) NOT NULL,
    Marks INT NOT NULL DEFAULT(1),
    CONSTRAINT FK_Questions_Quizzes FOREIGN KEY(QuizID)
        REFERENCES dbo.Quizzes(QuizID),
    CONSTRAINT CK_Questions_Marks CHECK(Marks > 0)
);
GO

CREATE TABLE dbo.QuestionOptions(
    OptionID INT IDENTITY(1,1) PRIMARY KEY,
    QuestionID INT NOT NULL,
    OptionText NVARCHAR(300) NOT NULL,
    IsCorrect BIT NOT NULL DEFAULT(0),
    CONSTRAINT FK_Options_Questions FOREIGN KEY(QuestionID)
        REFERENCES dbo.Questions(QuestionID)
);
GO

CREATE TABLE dbo.QuizAttempts(
    AttemptID INT IDENTITY(1,1) PRIMARY KEY,
    QuizID INT NOT NULL,
    StudentID INT NOT NULL,
    AttemptedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
    Score INT NOT NULL DEFAULT(0),
    CONSTRAINT FK_Attempts_Quiz FOREIGN KEY(QuizID)
        REFERENCES dbo.Quizzes(QuizID),
    CONSTRAINT FK_Attempts_Student FOREIGN KEY(StudentID)
        REFERENCES dbo.Users(UserID)
);
GO

CREATE TABLE dbo.QuizAnswers(
    QuizAnswerID INT IDENTITY(1,1) PRIMARY KEY,
    AttemptID INT NOT NULL,
    QuestionID INT NOT NULL,
    SelectedOptionID INT NULL,
    CONSTRAINT FK_Answers_Attempts FOREIGN KEY(AttemptID)
        REFERENCES dbo.QuizAttempts(AttemptID),
    CONSTRAINT FK_Answers_Questions FOREIGN KEY(QuestionID)
        REFERENCES dbo.Questions(QuestionID),
    CONSTRAINT FK_Answers_Options FOREIGN KEY(SelectedOptionID)
        REFERENCES dbo.QuestionOptions(OptionID)
);
GO

CREATE TABLE dbo.Assignments(
    AssignmentID INT IDENTITY(1,1) PRIMARY KEY,
    CourseID INT NOT NULL,
    AssignmentTitle NVARCHAR(150) NOT NULL,
    Instructions NVARCHAR(1000) NULL,
    DueDate DATETIME2 NULL,
    CONSTRAINT FK_Assignments_Courses FOREIGN KEY(CourseID)
        REFERENCES dbo.Courses(CourseID)
);
GO

CREATE TABLE dbo.Submissions(
    SubmissionID INT IDENTITY(1,1) PRIMARY KEY,
    AssignmentID INT NOT NULL,
    StudentID INT NOT NULL,
    SubmissionText NVARCHAR(MAX) NULL,
    SubmittedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
    MarksAwarded DECIMAL(6,2) NULL,
    Feedback NVARCHAR(1000) NULL,
    EvaluatedBy INT NULL,
    CONSTRAINT FK_Submissions_Assignment FOREIGN KEY(AssignmentID)
        REFERENCES dbo.Assignments(AssignmentID),
    CONSTRAINT FK_Submissions_Student FOREIGN KEY(StudentID)
        REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_Submissions_Evaluator FOREIGN KEY(EvaluatedBy)
        REFERENCES dbo.Users(UserID)
);
GO

CREATE TABLE dbo.LessonProgress(
    ProgressID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    LessonID INT NOT NULL,
    IsCompleted BIT NOT NULL DEFAULT(0),
    CompletedAt DATETIME2 NULL,
    CONSTRAINT FK_Progress_Student FOREIGN KEY(StudentID)
        REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_Progress_Lesson FOREIGN KEY(LessonID)
        REFERENCES dbo.Lessons(LessonID),
    CONSTRAINT UQ_Progress_StudentLesson UNIQUE(StudentID,LessonID)
);
GO

CREATE TABLE dbo.Certificates(
    CertificateID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    CertificateCode UNIQUEIDENTIFIER NOT NULL DEFAULT(NEWID()),
    IssuedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
    CONSTRAINT FK_Cert_Student FOREIGN KEY(StudentID)
        REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_Cert_Course FOREIGN KEY(CourseID)
        REFERENCES dbo.Courses(CourseID),
    CONSTRAINT UQ_Cert_StudentCourse UNIQUE(StudentID,CourseID)
);
GO

CREATE TABLE dbo.Discussions(
    DiscussionID INT IDENTITY(1,1) PRIMARY KEY,
    CourseID INT NOT NULL,
    UserID INT NOT NULL,
    Topic NVARCHAR(200) NOT NULL,
    Body NVARCHAR(2000) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
    CONSTRAINT FK_Discussions_Course FOREIGN KEY(CourseID)
        REFERENCES dbo.Courses(CourseID),
    CONSTRAINT FK_Discussions_User FOREIGN KEY(UserID)
        REFERENCES dbo.Users(UserID)
);
GO

CREATE TABLE dbo.Comments(
    CommentID INT IDENTITY(1,1) PRIMARY KEY,
    DiscussionID INT NOT NULL,
    UserID INT NOT NULL,
    CommentText NVARCHAR(1000) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
    CONSTRAINT FK_Comments_Discussion FOREIGN KEY(DiscussionID)
        REFERENCES dbo.Discussions(DiscussionID),
    CONSTRAINT FK_Comments_User FOREIGN KEY(UserID)
        REFERENCES dbo.Users(UserID)
);
GO

CREATE TABLE dbo.AuditLogs(
    AuditID BIGINT IDENTITY(1,1) PRIMARY KEY,
    TableName SYSNAME NOT NULL,
    ActionType NVARCHAR(10) NOT NULL,
    RecordID INT NULL,
    OldValue NVARCHAR(1000) NULL,
    NewValue NVARCHAR(1000) NULL,
    ChangedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
    ChangedBy SYSNAME NOT NULL DEFAULT(ORIGINAL_LOGIN())
);
GO




CREATE FUNCTION dbo.fn_CourseCompletionPercent
(
    @StudentID INT,
    @CourseID INT
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @Total INT, @Done INT;

    SELECT @Total = COUNT(*)
    FROM dbo.Lessons l
    INNER JOIN dbo.CourseModules m ON m.ModuleID = l.ModuleID
    WHERE m.CourseID = @CourseID;

    SELECT @Done = COUNT(*)
    FROM dbo.LessonProgress p
    INNER JOIN dbo.Lessons l ON l.LessonID = p.LessonID
    INNER JOIN dbo.CourseModules m ON m.ModuleID = l.ModuleID
    WHERE p.StudentID = @StudentID
      AND m.CourseID = @CourseID
      AND p.IsCompleted = 1;

    RETURN
        CASE
            WHEN ISNULL(@Total,0) = 0 THEN 0
            ELSE CAST((100.0 * ISNULL(@Done,0) / @Total) AS DECIMAL(5,2))
        END;
END;
GO

CREATE FUNCTION dbo.fn_QuizPercentage
(
    @Score INT,
    @TotalMarks INT
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    RETURN
        CASE
            WHEN ISNULL(@TotalMarks,0) <= 0 THEN 0
            ELSE CAST((100.0 * @Score / @TotalMarks) AS DECIMAL(5,2))
        END;
END;
GO





CREATE VIEW dbo.vw_CourseEnrollmentSummary
AS
SELECT
    c.CourseID,
    c.CourseTitle,
    u.FullName AS InstructorName,
    COUNT(e.EnrollmentID) AS EnrollmentCount,
    SUM(CASE WHEN e.Status='Completed' THEN 1 ELSE 0 END) AS CompletedCount
FROM dbo.Courses c
INNER JOIN dbo.Users u ON u.UserID = c.InstructorID
LEFT JOIN dbo.Enrollments e ON e.CourseID = c.CourseID
GROUP BY c.CourseID, c.CourseTitle, u.FullName;
GO

CREATE VIEW dbo.vw_StudentProgress
AS
SELECT
    u.UserID AS StudentID,
    u.FullName,
    c.CourseID,
    c.CourseTitle,
    dbo.fn_CourseCompletionPercent(u.UserID,c.CourseID) AS CompletionPercent
FROM dbo.Users u
INNER JOIN dbo.Enrollments e ON e.StudentID = u.UserID
INNER JOIN dbo.Courses c ON c.CourseID = e.CourseID;
GO





CREATE PROCEDURE dbo.usp_Login
    @Email NVARCHAR(150),
    @Password NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT u.UserID, u.FullName, u.Email, r.RoleName
    FROM dbo.Users u
    INNER JOIN dbo.UserRoles ur ON ur.UserID = u.UserID
    INNER JOIN dbo.Roles r ON r.RoleID = ur.RoleID
    WHERE u.Email = @Email
      AND u.PasswordHash =
          HASHBYTES('SHA2_256', CONVERT(VARBINARY(4000),@Password))
      AND u.IsActive = 1;
END;
GO

CREATE PROCEDURE dbo.usp_AddCourse
    @CategoryID INT = NULL,
    @InstructorID INT,
    @CourseTitle NVARCHAR(150),
    @Description NVARCHAR(1000) = NULL,
    @IsPublished BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.Users
        WHERE UserID = @InstructorID
    )
    BEGIN
        RAISERROR('Instructor account does not exist.',16,1);
        RETURN;
    END;

    INSERT INTO dbo.Courses
    (
        CategoryID,InstructorID,CourseTitle,Description,IsPublished
    )
    VALUES
    (
        @CategoryID,@InstructorID,@CourseTitle,@Description,@IsPublished
    );

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS NewCourseID;
END;
GO

CREATE PROCEDURE dbo.usp_UpdateCourse
    @CourseID INT,
    @CourseTitle NVARCHAR(150),
    @Description NVARCHAR(1000),
    @IsPublished BIT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Courses
    SET CourseTitle = @CourseTitle,
        Description = @Description,
        IsPublished = @IsPublished
    WHERE CourseID = @CourseID;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('Course not found.',16,1);
        RETURN;
    END;
END;
GO

CREATE PROCEDURE dbo.usp_DeleteCourse
    @CourseID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1 FROM dbo.Enrollments
        WHERE CourseID = @CourseID
    )
    BEGIN
        RAISERROR('Cannot delete a course that has enrollments.',16,1);
        RETURN;
    END;

    DELETE FROM dbo.Courses
    WHERE CourseID = @CourseID;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('Course not found.',16,1);
        RETURN;
    END;
END;
GO

CREATE PROCEDURE dbo.usp_EnrollStudent
    @StudentID INT,
    @CourseID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.Enrollments
        WHERE StudentID = @StudentID
          AND CourseID = @CourseID
    )
    BEGIN
        RAISERROR('Student is already enrolled in this course.',16,1);
        RETURN;
    END;

    INSERT INTO dbo.Enrollments(StudentID,CourseID)
    VALUES(@StudentID,@CourseID);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS EnrollmentID;
END;
GO

CREATE PROCEDURE dbo.usp_MarkLessonComplete
    @StudentID INT,
    @LessonID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.LessonProgress
        WHERE StudentID = @StudentID
          AND LessonID = @LessonID
    )
    BEGIN
        UPDATE dbo.LessonProgress
        SET IsCompleted = 1,
            CompletedAt = SYSDATETIME()
        WHERE StudentID = @StudentID
          AND LessonID = @LessonID;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.LessonProgress
        (
            StudentID,LessonID,IsCompleted,CompletedAt
        )
        VALUES
        (
            @StudentID,@LessonID,1,SYSDATETIME()
        );
    END;
END;
GO

CREATE PROCEDURE dbo.usp_EvaluateSubmission
    @SubmissionID INT,
    @EvaluatorID INT,
    @Marks DECIMAL(6,2),
    @Feedback NVARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;

    IF @Marks < 0
    BEGIN
        RAISERROR('Marks cannot be negative.',16,1);
        RETURN;
    END;

    UPDATE dbo.Submissions
    SET MarksAwarded = @Marks,
        Feedback = @Feedback,
        EvaluatedBy = @EvaluatorID
    WHERE SubmissionID = @SubmissionID;

    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('Submission not found.',16,1);
        RETURN;
    END;
END;
GO

CREATE PROCEDURE dbo.usp_GetCourseLessons
    @CourseID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        m.ModuleTitle,
        l.LessonID,
        l.LessonTitle,
        l.LessonContent,
        l.LessonOrder
    FROM dbo.CourseModules m
    INNER JOIN dbo.Lessons l ON l.ModuleID = m.ModuleID
    WHERE m.CourseID = @CourseID
    ORDER BY m.ModuleOrder,l.LessonOrder;
END;
GO




CREATE TRIGGER dbo.trg_Courses_Audit
ON dbo.Courses
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.AuditLogs
    (
        TableName,ActionType,RecordID,OldValue,NewValue
    )
    SELECT
        'Courses',
        CASE
            WHEN d.CourseID IS NULL THEN 'INSERT'
            WHEN i.CourseID IS NULL THEN 'DELETE'
            ELSE 'UPDATE'
        END,
        COALESCE(i.CourseID,d.CourseID),
        CASE
            WHEN d.CourseID IS NULL THEN NULL
            ELSE CONCAT('Title=',d.CourseTitle,
                        '; Published=',d.IsPublished)
        END,
        CASE
            WHEN i.CourseID IS NULL THEN NULL
            ELSE CONCAT('Title=',i.CourseTitle,
                        '; Published=',i.IsPublished)
        END
    FROM inserted i
    FULL OUTER JOIN deleted d
        ON d.CourseID = i.CourseID;
END;
GO

CREATE TRIGGER dbo.trg_Enrollments_Audit
ON dbo.Enrollments
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.AuditLogs
    (
        TableName,ActionType,RecordID,OldValue,NewValue
    )
    SELECT
        'Enrollments',
        CASE
            WHEN d.EnrollmentID IS NULL THEN 'INSERT'
            WHEN i.EnrollmentID IS NULL THEN 'DELETE'
            ELSE 'UPDATE'
        END,
        COALESCE(i.EnrollmentID,d.EnrollmentID),
        CASE
            WHEN d.EnrollmentID IS NULL THEN NULL
            ELSE CONCAT('Status=',d.Status,
                        '; StudentID=',d.StudentID,
                        '; CourseID=',d.CourseID)
        END,
        CASE
            WHEN i.EnrollmentID IS NULL THEN NULL
            ELSE CONCAT('Status=',i.Status,
                        '; StudentID=',i.StudentID,
                        '; CourseID=',i.CourseID)
        END
    FROM inserted i
    FULL OUTER JOIN deleted d
        ON d.EnrollmentID = i.EnrollmentID;
END;
GO




CREATE NONCLUSTERED INDEX IX_Courses_InstructorID
ON dbo.Courses(InstructorID)
INCLUDE(CourseTitle,IsPublished);
GO

CREATE NONCLUSTERED INDEX IX_Enrollments_Course_Status
ON dbo.Enrollments(CourseID,Status)
INCLUDE(StudentID,EnrolledAt);
GO

CREATE NONCLUSTERED INDEX IX_LessonProgress_Student_Completed
ON dbo.LessonProgress(StudentID,IsCompleted)
INCLUDE(LessonID,CompletedAt);
GO

CREATE NONCLUSTERED INDEX IX_Submissions_Assignment_Student
ON dbo.Submissions(AssignmentID,StudentID)
INCLUDE(MarksAwarded,SubmittedAt);
GO

/* ============================================================
   PART 7 - DEMO DATA
   ============================================================ */

IF NOT EXISTS(SELECT 1 FROM dbo.Roles WHERE RoleName='Admin')
BEGIN
    INSERT INTO dbo.Roles(RoleName)
    VALUES('Admin'),('Instructor'),('Student'),('Evaluator');
END;
GO

DECLARE @AdminRole INT =
    (SELECT RoleID FROM dbo.Roles WHERE RoleName='Admin');

DECLARE @InstructorRole INT =
    (SELECT RoleID FROM dbo.Roles WHERE RoleName='Instructor');

DECLARE @StudentRole INT =
    (SELECT RoleID FROM dbo.Roles WHERE RoleName='Student');

DECLARE @EvaluatorRole INT =
    (SELECT RoleID FROM dbo.Roles WHERE RoleName='Evaluator');

IF NOT EXISTS
(
    SELECT 1 FROM dbo.Users
    WHERE Email='admin@cyberacademy.local'
)
BEGIN
    INSERT INTO dbo.Users(FullName,Email,PasswordHash)
    VALUES
    (
        'System Admin',
        'admin@cyberacademy.local',
        HASHBYTES('SHA2_256',CONVERT(VARBINARY(4000),'Admin123!'))
    );
END;

IF NOT EXISTS
(
    SELECT 1 FROM dbo.Users
    WHERE Email='instructor@cyberacademy.local'
)
BEGIN
    INSERT INTO dbo.Users(FullName,Email,PasswordHash)
    VALUES
    (
        'Demo Instructor',
        'instructor@cyberacademy.local',
        HASHBYTES('SHA2_256',CONVERT(VARBINARY(4000),'Teach123!'))
    );
END;

IF NOT EXISTS
(
    SELECT 1 FROM dbo.Users
    WHERE Email='student@cyberacademy.local'
)
BEGIN
    INSERT INTO dbo.Users(FullName,Email,PasswordHash)
    VALUES
    (
        'Demo Student',
        'student@cyberacademy.local',
        HASHBYTES('SHA2_256',CONVERT(VARBINARY(4000),'Student123!'))
    );
END;
GO

DECLARE @A INT =
    (SELECT UserID FROM dbo.Users WHERE Email='admin@cyberacademy.local');

DECLARE @I INT =
    (SELECT UserID FROM dbo.Users WHERE Email='instructor@cyberacademy.local');

DECLARE @S INT =
    (SELECT UserID FROM dbo.Users WHERE Email='student@cyberacademy.local');

DECLARE @AR INT =
    (SELECT RoleID FROM dbo.Roles WHERE RoleName='Admin');

DECLARE @IR INT =
    (SELECT RoleID FROM dbo.Roles WHERE RoleName='Instructor');

DECLARE @SR INT =
    (SELECT RoleID FROM dbo.Roles WHERE RoleName='Student');

IF NOT EXISTS(SELECT 1 FROM dbo.UserRoles WHERE UserID=@A AND RoleID=@AR)
    INSERT INTO dbo.UserRoles(UserID,RoleID) VALUES(@A,@AR);

IF NOT EXISTS(SELECT 1 FROM dbo.UserRoles WHERE UserID=@I AND RoleID=@IR)
    INSERT INTO dbo.UserRoles(UserID,RoleID) VALUES(@I,@IR);

IF NOT EXISTS(SELECT 1 FROM dbo.UserRoles WHERE UserID=@S AND RoleID=@SR)
    INSERT INTO dbo.UserRoles(UserID,RoleID) VALUES(@S,@SR);

IF NOT EXISTS
(
    SELECT 1 FROM dbo.Categories
    WHERE CategoryName='Cybersecurity'
)
BEGIN
    INSERT INTO dbo.Categories(CategoryName)
    VALUES('Cybersecurity');
END;
GO

DECLARE @InstructorID INT =
(
    SELECT UserID
    FROM dbo.Users
    WHERE Email='instructor@cyberacademy.local'
);

DECLARE @CategoryID INT =
(
    SELECT CategoryID
    FROM dbo.Categories
    WHERE CategoryName='Cybersecurity'
);

IF NOT EXISTS
(
    SELECT 1 FROM dbo.Courses
    WHERE CourseTitle='Cybersecurity Fundamentals'
)
BEGIN
    INSERT INTO dbo.Courses
    (
        CategoryID,InstructorID,CourseTitle,Description,IsPublished
    )
    VALUES
    (
        @CategoryID,
        @InstructorID,
        'Cybersecurity Fundamentals',
        'Introduction to safe computing and security principles.',
        1
    );
END;
GO

DECLARE @CourseID INT =
(
    SELECT CourseID
    FROM dbo.Courses
    WHERE CourseTitle='Cybersecurity Fundamentals'
);

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.CourseModules
    WHERE CourseID=@CourseID
      AND ModuleTitle='Getting Started'
)
BEGIN
    INSERT INTO dbo.CourseModules(CourseID,ModuleTitle,ModuleOrder)
    VALUES(@CourseID,'Getting Started',1);
END;
GO

DECLARE @ModuleID INT =
(
    SELECT TOP 1 ModuleID
    FROM dbo.CourseModules
    WHERE ModuleTitle='Getting Started'
);

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.Lessons
    WHERE ModuleID=@ModuleID
      AND LessonTitle='Security Basics'
)
BEGIN
    INSERT INTO dbo.Lessons
    (
        ModuleID,LessonTitle,LessonContent,LessonOrder
    )
    VALUES
    (
        @ModuleID,
        'Security Basics',
        'Learn basic cybersecurity concepts and safe practices.',
        1
    );
END;
GO


PRINT 'CyberAcademy database setup completed successfully.';
GO