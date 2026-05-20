using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Drawing;

namespace StudentSystem
{
    public partial class Register : System.Web.UI.Page
    {
        string connString = ConfigurationManager.ConnectionStrings["StudentConn"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                lblStatus.Text = "";
            }
        }

        // Toggles the visibility of Student fields based on the dropdown
        protected void ddlRole_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (ddlRole.SelectedValue == "Admin")
            {
                pnlStudentFields.Visible = false;
                // Disable validators for hidden fields so they don't block submission
                rfvName.Enabled = false;
                rfvDept.Enabled = false;
            }
            else
            {
                pnlStudentFields.Visible = true;
                // Re-enable validators
                rfvName.Enabled = true;
                rfvDept.Enabled = true;
            }

            lblStatus.Text = ""; // Clear any messages on switch
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                string identifier = txtEmail.Text.Trim(); // Will be Email for students, Username for admins
                string role = ddlRole.SelectedValue;

                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();

                    if (role == "Student")
                    {
                        // --- STUDENT REGISTRATION PATH ---

                        // 1. Check if email exists
                        string checkQuery = "SELECT COUNT(*) FROM Students WHERE Email = @Email";
                        using (SqlCommand checkCmd = new SqlCommand(checkQuery, conn))
                        {
                            checkCmd.Parameters.AddWithValue("@Email", identifier);
                            int exists = (int)checkCmd.ExecuteScalar();

                            if (exists > 0)
                            {
                                lblStatus.Text = "This email is already registered. Please sign in.";
                                lblStatus.ForeColor = Color.Red;
                                return;
                            }
                        }

                        // 2. Insert Student (Using your exact provided snippet)
                        string email = identifier; // Defining email variable for your snippet

                        // ... inside btnRegister_Click, after checking if the email exists ...
                        // Change 'Password' to 'PasswordHash' to match your database exactly
                        string insertQuery = @"INSERT INTO Students (FullName, Email, DepartmentName, PasswordHash, EnrollmentDate) 
                                               VALUES (@FullName, @Email, @DepartmentName, @PasswordHash, @EnrollmentDate)";

                        using (SqlCommand cmd = new SqlCommand(insertQuery, conn))
                        {
                            cmd.Parameters.AddWithValue("@FullName", txtFullName.Text.Trim());
                            cmd.Parameters.AddWithValue("@Email", email);

                            // I am assuming we are still using DepartmentName based on our previous work
                            cmd.Parameters.AddWithValue("@DepartmentName", ddlDepartment.SelectedValue);

                            // Change this parameter to match the new column name
                            cmd.Parameters.AddWithValue("@PasswordHash", txtPassword.Text.Trim());

                            cmd.Parameters.AddWithValue("@EnrollmentDate", DateTime.Today);

                            cmd.ExecuteNonQuery(); // <--- This will now execute successfully!

                            lblStatus.Text = "Account created successfully! You can now sign in.";
                            lblStatus.ForeColor = Color.Green;

                            txtFullName.Text = string.Empty;
                            txtEmail.Text = string.Empty;
                            ddlDepartment.SelectedIndex = 0;
                            txtPassword.Text = string.Empty;
                        }
                    }
                    else if (role == "Admin")
                    {
                        // --- ADMIN REGISTRATION PATH ---

                        // 1. Check if username exists in Admins table
                        string checkAdminQuery = "SELECT COUNT(*) FROM Admins WHERE Username = @Username";
                        using (SqlCommand checkCmd = new SqlCommand(checkAdminQuery, conn))
                        {
                            checkCmd.Parameters.AddWithValue("@Username", identifier);
                            int exists = (int)checkCmd.ExecuteScalar();

                            if (exists > 0)
                            {
                                lblStatus.Text = "This username is taken. Try another or sign in.";
                                lblStatus.ForeColor = Color.Red;
                                return;
                            }
                        }

                        // 2. Insert Admin (Assuming your Admins table has 'Username' and 'PasswordHash' columns)
                        string insertAdminQuery = "INSERT INTO Admins (Username, PasswordHash) VALUES (@Username, @PasswordHash)";
                        using (SqlCommand cmd = new SqlCommand(insertAdminQuery, conn))
                        {
                            cmd.Parameters.AddWithValue("@Username", identifier);
                            cmd.Parameters.AddWithValue("@PasswordHash", txtPassword.Text.Trim());

                            cmd.ExecuteNonQuery();

                            lblStatus.Text = "Admin account created successfully! You can now sign in.";
                            lblStatus.ForeColor = Color.Green;

                            txtEmail.Text = string.Empty;
                            txtPassword.Text = string.Empty;
                        }
                    }
                }
            }
        }
    }
}