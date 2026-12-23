# CyberAcademy
### Online Learning Management System

**CyberAcademy** is a desktop-based Online Learning Management System developed using C# Windows Forms and Microsoft SQL Server. The system provides separate interfaces for Admin, Instructor, and Student users and manages courses, enrollments, lessons, and student progress.

---

## 1. Project Overview

CyberAcademy is designed to provide a centralized platform for managing online learning activities. It connects a Windows Forms desktop application with a SQL Server database to store and manage academic information.

The project demonstrates the practical implementation of Advanced Database Management System concepts through database tables, relationships, stored procedures, views, functions, triggers, and indexes.

## 2. Project Objectives

- Develop a desktop-based learning management system.
- Implement role-based access for different users.
- Manage courses and student enrollments.
- Maintain lesson and student progress records.
- Implement database operations using SQL Server.
- Demonstrate practical ADBMS concepts.
- Maintain audit records for important database changes.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| C# | Application programming |
| Windows Forms | Desktop user interface |
| Microsoft SQL Server | Database management |
| SQL Server Management Studio (SSMS) | Database development and management |
| Visual Studio | Application development |
| ADO.NET | Database connectivity |
| GitHub | Source code hosting and version control |

## 4. User Roles

### Admin
- Access the administration dashboard.
- Manage courses.
- Add, update, and delete courses.
- View course enrollment summaries.
- View audit logs.

### Instructor
- Access the instructor dashboard.
- View and manage courses.
- Add and edit courses.
- View course summaries.

### Student
- Access the student dashboard.
- View available courses.
- Enroll in courses.
- View learning progress.
- Mark lessons as completed.

## 5. Main Application Features

- User login and authentication.
- Role-based dashboards.
- Course management.
- Course enrollment.
- Lesson progress tracking.
- Course enrollment reports.
- Student progress reports.
- Database audit logging.

## 6. Database Information

**Database Name:** `CyberAcademyDB`

The database contains tables for users, roles, courses, categories, learning paths, modules, lessons, enrollments, quizzes, assignments, submissions, certificates, discussions, comments, student progress, and audit logs.

### Database Objects

The SQL implementation includes:

- Tables with primary and foreign keys.
- User-defined functions.
- Views.
- Stored procedures.
- Database triggers.
- Nonclustered indexes.
- Constraints for data integrity.
- Demo records for testing.

The complete database creation script is available in:

`Database/CyberAcademyDB.sql`

## 7. Project Structure

```text
CyberAcademy/
│
├── Database/
│   └── CyberAcademyDB.sql
│
├── .gitignore
├── App.config
├── CyberAcademy.csproj
├── CyberAcademy.sln
├── DashboardForm.cs
├── DashboardForm.resx
├── Db.cs
├── LoginForm.cs
├── Program.cs
└── README.md
```

## 8. Installation and Setup

### Requirements

- Windows operating system.
- Visual Studio with Windows Forms development support.
- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- .NET version compatible with the supplied project file.

### Step 1: Clone or Download

Clone the repository:

```bash
git clone https://github.com/zohaibkabir26/CyberAcademy.git
```

Alternatively, download the repository as a ZIP file from GitHub.

### Step 2: Create the Database

1. Open SQL Server Management Studio.
2. Connect to your SQL Server instance.
3. Open `Database/CyberAcademyDB.sql`.
4. Execute the script on a fresh SQL Server environment.
5. Verify that `CyberAcademyDB` has been created successfully.

**Important:** The supplied SQL script creates a new database and its objects. Run it only in an environment where `CyberAcademyDB` does not already exist. Do not execute it again against an existing project database.

### Step 3: Configure Database Connection

Open `App.config` and update the connection string according to your SQL Server instance.

Example:

```xml
<connectionStrings>
    <add name="CyberAcademyDb"
         connectionString="Server=YOUR_SERVER_NAME;Database=CyberAcademyDB;Trusted_Connection=True;TrustServerCertificate=True;"
         providerName="Microsoft.Data.SqlClient" />
</connectionStrings>
```

Replace `YOUR_SERVER_NAME` with your local SQL Server instance name.

### Step 4: Open the Application

1. Open `CyberAcademy.sln` in Visual Studio.
2. Restore the required NuGet packages if prompted.
3. Build the solution.
4. Run the application.

## 9. Demo Login Credentials

The database script provides the following demo accounts:

| Role | Email | Password |
|---|---|---|
| Admin | admin@cyberacademy.local | Admin123! |
| Instructor | instructor@cyberacademy.local | Teach123! |
| Student | student@cyberacademy.local | Student123! |

**Note:** These are demonstration credentials for academic testing only. Do not use them for a production deployment.

## 10. GitHub Repository

The complete project source code and database script are available here:

**Repository:**  
https://github.com/zohaibkabir26/CyberAcademy

## 11. Academic Project

**Project Name:** CyberAcademy – Online Learning Management System

**Project Domain:** Database Management System

**Course:** Advanced Database Management System (ADBMS)

**Programming Language:** C#

**Database:** Microsoft SQL Server

## 12. Conclusion

CyberAcademy demonstrates the development of a database-driven desktop application using C# Windows Forms and Microsoft SQL Server. It provides practical implementation of database management concepts, role-based access, course administration, enrollment management, and student progress tracking.

The project represents the practical application of concepts studied in Advanced Database Management System.
