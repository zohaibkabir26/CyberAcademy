
using System;
using System.Data;
using System.Drawing;
using System.Windows.Forms;
using Microsoft.Data.SqlClient;

namespace CyberAcademy;

public class LoginForm : Form
{
    private readonly TextBox email = new()
    {
        Left = 30,
        Top = 45,
        Width = 280
    };

    private readonly TextBox password = new()
    {
        Left = 30,
        Top = 100,
        Width = 280,
        UseSystemPasswordChar = true
    };

    public LoginForm()
    {
        Text = "CyberAcademy - Login";
        Width = 380;
        Height = 250;
        StartPosition = FormStartPosition.CenterScreen;

        Controls.Add(new Label
        {
            Text = "Email",
            Left = 30,
            Top = 20,
            AutoSize = true
        });

        Controls.Add(email);

        Controls.Add(new Label
        {
            Text = "Password",
            Left = 30,
            Top = 75,
            AutoSize = true
        });

        Controls.Add(password);

        var login = new Button
        {
            Text = "Login",
            Left = 30,
            Top = 150,
            Width = 120
        };

        login.Click += Login_Click;
        Controls.Add(login);
    }

    private void Login_Click(object? sender, EventArgs e)
    {
        try
        {
            var result = Db.Query(
                @"SELECT TOP 1
                    u.UserID,
                    u.FullName,
                    u.Email,
                    r.RoleName
                  FROM dbo.Users u
                  JOIN dbo.UserRoles ur
                    ON ur.UserID = u.UserID
                  JOIN dbo.Roles r
                    ON r.RoleID = ur.RoleID
                  WHERE u.Email = @Email
                    AND u.PasswordHash =
                    HASHBYTES(
                        'SHA2_256',
                        CONVERT(VARCHAR(4000), @Password)
                    )
                    AND u.IsActive = 1",

                new SqlParameter("@Email", email.Text.Trim()),
                new SqlParameter("@Password", password.Text)
            );

            if (result.Rows.Count == 0)
            {
                MessageBox.Show(
                    "Login failed. Check email and password."
                );
                return;
            }

            var row = result.Rows[0];

            Hide();

            using var dashboard = new DashboardForm(
                Convert.ToInt32(row["UserID"]),
                Convert.ToString(row["FullName"]) ?? "User",
                Convert.ToString(row["RoleName"]) ?? "User"
            );

            dashboard.ShowDialog();
            Show();
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                "Database/login error:\n" + ex.Message,
                "CyberAcademy"
            );
        }
    }
}
