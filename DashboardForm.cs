
using System;
using System.Data;
using System.Drawing;
using System.Windows.Forms;
using Microsoft.Data.SqlClient;

namespace CyberAcademy;

public class DashboardForm : Form
{
    private readonly int userId;
    private readonly string role;

    private readonly Color navy = Color.FromArgb(20, 35, 60);
    private readonly Color blue = Color.FromArgb(37, 99, 235);
    private readonly Color background = Color.FromArgb(241, 245, 249);
    private readonly Color textColor = Color.FromArgb(30, 41, 59);

    private readonly DataGridView grid = new();
    private readonly Label status = new();
    private readonly Label heading = new();
    private readonly Label welcome = new();

    public DashboardForm(int id, string name, string userRole)
    {
        userId = id;
        role = userRole;

        Text = "CyberAcademy | Learning Management System";
        Width = 1200;
        Height = 750;
        MinimumSize = new Size(950, 600);
        StartPosition = FormStartPosition.CenterScreen;
        BackColor = background;
        Font = new Font("Segoe UI", 10);

        TableLayoutPanel root = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 2,
            RowCount = 1,
            BackColor = background
        };

        root.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 230));
        root.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        root.RowStyles.Add(new RowStyle(SizeType.Percent, 100));

        Panel sidebar = BuildSidebar();
        Panel mainArea = BuildMainArea(name);

        root.Controls.Add(sidebar, 0, 0);
        root.Controls.Add(mainArea, 1, 0);

        Controls.Add(root);

        LoadCourses();
    }

    // SIDEBAR
    private Panel BuildSidebar()
    {
        Panel sidebar = new()
        {
            Dock = DockStyle.Fill,
            BackColor = navy
        };

        TableLayoutPanel layout = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 4,
            BackColor = navy
        };

        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 85));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 40));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 55));

        Label logo = new()
        {
            Text = "CYBERACADEMY",
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 16, FontStyle.Bold),
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleCenter
        };

        Label menuTitle = new()
        {
            Text = role.ToUpper() + " MENU",
            ForeColor = Color.LightGray,
            Font = new Font("Segoe UI", 9, FontStyle.Bold),
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            Padding = new Padding(20, 0, 0, 0)
        };

        FlowLayoutPanel menu = new()
        {
            Dock = DockStyle.Fill,
            BackColor = navy,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            AutoScroll = true,
            Padding = new Padding(10, 8, 10, 8)
        };

        // ADMIN MENU
        if (role.Equals("Admin", StringComparison.OrdinalIgnoreCase))
        {
            AddMenuButton(menu, "Dashboard", LoadCourses);
            AddMenuButton(menu, "Course Management", LoadCourses);
            AddMenuButton(menu, "Add Course", AddCourse);
            AddMenuButton(menu, "Edit Selected Course", EditCourse);
            AddMenuButton(menu, "Delete Selected Course", DeleteCourse);
            AddMenuButton(menu, "Course Summary", LoadCourseSummary);
            AddMenuButton(menu, "Audit Logs", LoadAudit);
        }

        // INSTRUCTOR MENU
        else if (role.Equals("Instructor", StringComparison.OrdinalIgnoreCase))
        {
            AddMenuButton(menu, "Dashboard", LoadCourses);
            AddMenuButton(menu, "My Courses", LoadCourses);
            AddMenuButton(menu, "Add Course", AddCourse);
            AddMenuButton(menu, "Edit Selected Course", EditCourse);
            AddMenuButton(menu, "Course Summary", LoadCourseSummary);
        }

        // STUDENT MENU
        else if (role.Equals("Student", StringComparison.OrdinalIgnoreCase))
        {
            AddMenuButton(menu, "Dashboard", LoadCourses);
            AddMenuButton(menu, "Available Courses", LoadCourses);
            AddMenuButton(menu, "Student Progress", LoadStudentProgress);
            AddMenuButton(menu, "Enroll in Course", EnrollDemo);
            AddMenuButton(menu, "Complete Lesson", MarkDemoLesson);
        }

        Button logout = new()
        {
            Text = "LOGOUT",
            Dock = DockStyle.Fill,
            FlatStyle = FlatStyle.Flat,
            BackColor = Color.FromArgb(185, 45, 55),
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 11, FontStyle.Bold),
            Cursor = Cursors.Hand
        };

        logout.FlatAppearance.BorderSize = 0;
        logout.Click += Logout_Click;

        layout.Controls.Add(logo, 0, 0);
        layout.Controls.Add(menuTitle, 0, 1);
        layout.Controls.Add(menu, 0, 2);
        layout.Controls.Add(logout, 0, 3);

        sidebar.Controls.Add(layout);
        return sidebar;
    }

    private void AddMenuButton(Control parent, string title, Action action)
    {
        Button button = new()
        {
            Text = title,
            Width = 185,
            Height = 43,
            Margin = new Padding(0, 3, 0, 3),
            FlatStyle = FlatStyle.Flat,
            BackColor = navy,
            ForeColor = Color.White,
            TextAlign = ContentAlignment.MiddleLeft,
            Font = new Font("Segoe UI", 10),
            Cursor = Cursors.Hand
        };

        button.FlatAppearance.BorderSize = 0;
        button.FlatAppearance.MouseOverBackColor =
            Color.FromArgb(39, 65, 100);

        button.Click += (_, _) => Safe(action);
        parent.Controls.Add(button);
    }

    // MAIN AREA
    private Panel BuildMainArea(string name)
    {
        Panel main = new()
        {
            Dock = DockStyle.Fill,
            BackColor = background,
            Padding = new Padding(25)
        };

        TableLayoutPanel layout = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 3,
            BackColor = background
        };

        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));

        Panel top = new()
        {
            Dock = DockStyle.Fill,
            BackColor = background
        };

        heading.Text = "Dashboard";
        heading.Font = new Font("Segoe UI", 21, FontStyle.Bold);
        heading.ForeColor = textColor;
        heading.Dock = DockStyle.Top;
        heading.Height = 43;

        welcome.Text = $"Welcome, {name}  |  {role}";
        welcome.ForeColor = Color.FromArgb(100, 116, 139);
        welcome.Font = new Font("Segoe UI", 11);
        welcome.Dock = DockStyle.Top;
        welcome.Height = 35;

        top.Controls.Add(welcome);
        top.Controls.Add(heading);

        grid.Dock = DockStyle.Fill;
        grid.BackgroundColor = Color.White;
        grid.BorderStyle = BorderStyle.None;
        grid.ReadOnly = true;
        grid.AllowUserToAddRows = false;
        grid.AllowUserToDeleteRows = false;
        grid.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        grid.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
        grid.MultiSelect = false;
        grid.RowHeadersVisible = false;
        grid.EnableHeadersVisualStyles = false;
        grid.ColumnHeadersHeight = 45;
        grid.RowTemplate.Height = 38;

        grid.ColumnHeadersDefaultCellStyle.BackColor = navy;
        grid.ColumnHeadersDefaultCellStyle.ForeColor = Color.White;
        grid.ColumnHeadersDefaultCellStyle.Font =
            new Font("Segoe UI", 10, FontStyle.Bold);

        grid.DefaultCellStyle.Font = new Font("Segoe UI", 10);
        grid.DefaultCellStyle.SelectionBackColor =
            Color.FromArgb(219, 234, 254);
        grid.DefaultCellStyle.SelectionForeColor = textColor;

        grid.AlternatingRowsDefaultCellStyle.BackColor =
            Color.FromArgb(245, 248, 252);

        Panel tablePanel = new()
        {
            Dock = DockStyle.Fill,
            BackColor = Color.White,
            Padding = new Padding(12)
        };

        tablePanel.Controls.Add(grid);

        status.Dock = DockStyle.Fill;
        status.Height = 35;
        status.ForeColor = Color.FromArgb(71, 85, 105);
        status.BackColor = Color.White;
        status.Padding = new Padding(10, 0, 0, 0);
        status.TextAlign = ContentAlignment.MiddleLeft;

        layout.Controls.Add(top, 0, 0);
        layout.Controls.Add(tablePanel, 0, 1);
        layout.Controls.Add(status, 0, 2);

        main.Controls.Add(layout);
        return main;
    }

    // ERROR HANDLING
    private void Safe(Action action)
    {
        try
        {
            action();
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                ex.Message,
                "CyberAcademy Error",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error
            );
        }
    }

    // DISPLAY TABLE
    private void ShowTable(DataTable table, string message)
    {
        grid.DataSource = table;
        heading.Text = message;
        status.Text = $"  {message}  |  Total Records: {table.Rows.Count}";
    }

    // COURSE LIST
    private void LoadCourses()
    {
        DataTable table = Db.Query(
            @"SELECT
                c.CourseID,
                c.CategoryID,
                c.InstructorID,
                c.CourseTitle,
                c.Description,
                c.IsPublished,
                cat.CategoryName,
                u.FullName AS InstructorName
              FROM dbo.Courses c
              LEFT JOIN dbo.Categories cat
                ON c.CategoryID = cat.CategoryID
              LEFT JOIN dbo.Users u
                ON c.InstructorID = u.UserID
              ORDER BY c.CourseID DESC"
        );

        ShowTable(table, "Course Management");

        if (grid.Columns.Contains("CategoryID"))
            grid.Columns["CategoryID"].Visible = false;

        if (grid.Columns.Contains("InstructorID"))
            grid.Columns["InstructorID"].Visible = false;
    }

    // CHECK COURSE PERMISSION
    private void CheckCoursePermission()
    {
        if (!role.Equals("Admin", StringComparison.OrdinalIgnoreCase) &&
            !role.Equals("Instructor", StringComparison.OrdinalIgnoreCase))
        {
            throw new InvalidOperationException(
                "You do not have permission to manage courses."
            );
        }
    }

    // COURSE INPUT
    private sealed class CourseInput
    {
        public string Title { get; set; } = "";
        public string Description { get; set; } = "";
        public bool IsPublished { get; set; }
        public int CategoryID { get; set; }
        public int InstructorID { get; set; }
    }

    // ADD / EDIT DIALOG
    private CourseInput? OpenCourseDialog(bool isEdit, DataRowView? selected)
    {
        Form dialog = new()
        {
            Text = isEdit ? "Edit Course" : "Add New Course",
            Width = 520,
            Height = isEdit ? 360 : 510,
            StartPosition = FormStartPosition.CenterParent,
            FormBorderStyle = FormBorderStyle.FixedDialog,
            MaximizeBox = false,
            MinimizeBox = false,
            BackColor = Color.White,
            Font = new Font("Segoe UI", 10)
        };

        Label titleLabel = new()
        {
            Text = "Course Title",
            Left = 25,
            Top = 20,
            Width = 420
        };

        TextBox titleBox = new()
        {
            Left = 25,
            Top = 48,
            Width = 445,
            Text = isEdit ? Convert.ToString(selected!["CourseTitle"]) : ""
        };

        Label descriptionLabel = new()
        {
            Text = "Description",
            Left = 25,
            Top = 90,
            Width = 420
        };

        TextBox descriptionBox = new()
        {
            Left = 25,
            Top = 118,
            Width = 445,
            Height = 75,
            Multiline = true,
            ScrollBars = ScrollBars.Vertical,
            Text = isEdit ? Convert.ToString(selected!["Description"]) : ""
        };

        CheckBox publishedBox = new()
        {
            Text = "Published",
            Left = 25,
            Top = 205,
            Width = 150,
            Checked = isEdit &&
                Convert.ToBoolean(selected!["IsPublished"])
        };

        ComboBox categoryBox = new()
        {
            Left = 25,
            Top = 270,
            Width = 210,
            DropDownStyle = ComboBoxStyle.DropDownList
        };

        ComboBox instructorBox = new()
        {
            Left = 260,
            Top = 270,
            Width = 210,
            DropDownStyle = ComboBoxStyle.DropDownList
        };

        if (!isEdit)
        {
            Label categoryLabel = new()
            {
                Text = "Category",
                Left = 25,
                Top = 240,
                Width = 210
            };

            Label instructorLabel = new()
            {
                Text = "Instructor",
                Left = 260,
                Top = 240,
                Width = 210
            };

            DataTable categories = Db.Query(
                "SELECT CategoryID, CategoryName FROM dbo.Categories ORDER BY CategoryName"
            );

            DataTable instructors = Db.Query(
                @"SELECT u.UserID, u.FullName
                  FROM dbo.Users u
                  INNER JOIN dbo.UserRoles ur ON ur.UserID = u.UserID
                  INNER JOIN dbo.Roles r ON r.RoleID = ur.RoleID
                  WHERE r.RoleName = 'Instructor'
                    AND u.IsActive = 1
                  ORDER BY u.FullName"
            );

            categoryBox.DataSource = categories;
            categoryBox.DisplayMember = "CategoryName";
            categoryBox.ValueMember = "CategoryID";

            instructorBox.DataSource = instructors;
            instructorBox.DisplayMember = "FullName";
            instructorBox.ValueMember = "UserID";

            dialog.Controls.Add(categoryLabel);
            dialog.Controls.Add(instructorLabel);
            dialog.Controls.Add(categoryBox);
            dialog.Controls.Add(instructorBox);
        }

        Button saveButton = new()
        {
            Text = isEdit ? "Update Course" : "Add Course",
            Left = 260,
            Top = isEdit ? 250 : 340,
            Width = 130,
            Height = 40,
            BackColor = blue,
            ForeColor = Color.White,
            FlatStyle = FlatStyle.Flat,
            DialogResult = DialogResult.OK
        };

        Button cancelButton = new()
        {
            Text = "Cancel",
            Left = 400,
            Top = isEdit ? 250 : 340,
            Width = 70,
            Height = 40,
            DialogResult = DialogResult.Cancel
        };

        saveButton.FlatAppearance.BorderSize = 0;

        dialog.Controls.Add(titleLabel);
        dialog.Controls.Add(titleBox);
        dialog.Controls.Add(descriptionLabel);
        dialog.Controls.Add(descriptionBox);
        dialog.Controls.Add(publishedBox);
        dialog.Controls.Add(saveButton);
        dialog.Controls.Add(cancelButton);

        dialog.AcceptButton = saveButton;
        dialog.CancelButton = cancelButton;

        if (dialog.ShowDialog(this) != DialogResult.OK)
            return null;

        if (string.IsNullOrWhiteSpace(titleBox.Text))
        {
            throw new InvalidOperationException(
                "Course title is required."
            );
        }

        CourseInput input = new()
        {
            Title = titleBox.Text.Trim(),
            Description = descriptionBox.Text.Trim(),
            IsPublished = publishedBox.Checked
        };

        if (!isEdit)
        {
            if (categoryBox.SelectedValue == null ||
                instructorBox.SelectedValue == null)
            {
                throw new InvalidOperationException(
                    "Please select a category and instructor."
                );
            }

            input.CategoryID = Convert.ToInt32(categoryBox.SelectedValue);
            input.InstructorID = Convert.ToInt32(instructorBox.SelectedValue);
        }

        return input;
    }

    // ADD COURSE
    private void AddCourse()
    {
        CheckCoursePermission();

        CourseInput? input = OpenCourseDialog(false, null);

        if (input == null)
            return;

        Db.ExecuteProcedure(
            "dbo.usp_AddCourse",
            new SqlParameter("@CategoryID", input.CategoryID),
            new SqlParameter("@InstructorID", input.InstructorID),
            new SqlParameter("@CourseTitle", input.Title),
            new SqlParameter("@Description", input.Description),
            new SqlParameter("@IsPublished", input.IsPublished)
        );

        MessageBox.Show("Course added successfully.", "CyberAcademy");
        LoadCourses();
    }

    // GET SELECTED COURSE
    private DataRowView GetSelectedCourse()
    {
        if (grid.CurrentRow == null ||
            grid.CurrentRow.DataBoundItem is not DataRowView selected)
        {
            throw new InvalidOperationException(
                "Please select a course from the table first."
            );
        }

        return selected;
    }

    // EDIT COURSE
    private void EditCourse()
    {
        CheckCoursePermission();

        DataRowView selected = GetSelectedCourse();

        CourseInput? input = OpenCourseDialog(true, selected);

        if (input == null)
            return;

        Db.ExecuteProcedure(
            "dbo.usp_UpdateCourse",
            new SqlParameter(
                "@CourseID",
                Convert.ToInt32(selected["CourseID"])
            ),
            new SqlParameter("@CourseTitle", input.Title),
            new SqlParameter("@Description", input.Description),
            new SqlParameter("@IsPublished", input.IsPublished)
        );

        MessageBox.Show("Course updated successfully.", "CyberAcademy");
        LoadCourses();
    }

    // DELETE COURSE
    private void DeleteCourse()
    {
        if (!role.Equals("Admin", StringComparison.OrdinalIgnoreCase))
        {
            throw new InvalidOperationException(
                "Only Admin can delete courses."
            );
        }

        DataRowView selected = GetSelectedCourse();

        int courseId = Convert.ToInt32(selected["CourseID"]);
        string courseTitle = Convert.ToString(selected["CourseTitle"]) ?? "";

        DialogResult result = MessageBox.Show(
            $"Are you sure you want to delete '{courseTitle}'?",
            "Confirm Delete",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Warning
        );

        if (result != DialogResult.Yes)
            return;

        Db.ExecuteProcedure(
            "dbo.usp_DeleteCourse",
            new SqlParameter("@CourseID", courseId)
        );

        MessageBox.Show("Course deleted successfully.", "CyberAcademy");
        LoadCourses();
    }

    // COURSE SUMMARY
    private void LoadCourseSummary()
    {
        ShowTable(
            Db.Query("SELECT * FROM dbo.vw_CourseEnrollmentSummary"),
            "Course Summary"
        );
    }

    // STUDENT PROGRESS
    private void LoadStudentProgress()
    {
        ShowTable(
            Db.Query(
                "SELECT * FROM dbo.vw_StudentProgress WHERE StudentID=@id",
                new SqlParameter("@id", userId)
            ),
            "Student Progress"
        );
    }

    // AUDIT LOGS
    private void LoadAudit()
    {
        ShowTable(
            Db.Query(
                "SELECT TOP 200 * FROM dbo.AuditLogs ORDER BY ChangedAt DESC"
            ),
            "Audit Logs"
        );
    }

    // ENROLLMENT
    private void EnrollDemo()
    {
        var course = Db.Query(
            "SELECT TOP 1 CourseID FROM dbo.Courses ORDER BY CourseID"
        );

        if (course.Rows.Count == 0)
            throw new InvalidOperationException("No course exists.");

        Db.ExecuteProcedure(
            "dbo.usp_EnrollStudent",
            new SqlParameter("@StudentID", userId),
            new SqlParameter(
                "@CourseID",
                Convert.ToInt32(course.Rows[0]["CourseID"])
            )
        );

        MessageBox.Show("Enrollment procedure executed.", "CyberAcademy");
        LoadCourseSummary();
    }

    // LESSON COMPLETION
    private void MarkDemoLesson()
    {
        var lesson = Db.Query(
            @"SELECT TOP 1 l.LessonID
              FROM dbo.Lessons l
              JOIN dbo.CourseModules m
                ON m.ModuleID=l.ModuleID
              ORDER BY l.LessonID"
        );

        if (lesson.Rows.Count == 0)
            throw new InvalidOperationException("No lesson exists.");

        Db.ExecuteProcedure(
            "dbo.usp_MarkLessonComplete",
            new SqlParameter("@StudentID", userId),
            new SqlParameter(
                "@LessonID",
                Convert.ToInt32(lesson.Rows[0]["LessonID"])
            )
        );

        MessageBox.Show("Lesson progress saved.", "CyberAcademy");
        LoadStudentProgress();
    }

    // LOGOUT
    private void Logout_Click(object? sender, EventArgs e)
    {
        DialogResult result = MessageBox.Show(
            "Are you sure you want to logout?",
            "CyberAcademy Logout",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question
        );

        if (result == DialogResult.Yes)
            Close();
    }
}
