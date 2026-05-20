using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
using System.Text;
using System.Collections.Generic;

namespace StudentSystem
{
    public partial class Default : System.Web.UI.Page
    {
        string connString = ConfigurationManager.ConnectionStrings["StudentConn"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["AdminUser"] == null)
            {
                Response.Redirect("Login.aspx");
            }

            if (!IsPostBack)
            {
                lblSessionInfo.Text = $"Welcome, {Session["AdminUser"].ToString()}!";
                txtAttendanceDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                RefreshDashboard();
                LoadStudentDropdown();
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }

        private void RefreshDashboard()
        {
            LoadStudents();
        }

        // --- DYNAMIC ACADEMICS & TIMETABLE ---
        protected void ddlDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {
            string dept = ddlDepartment.SelectedValue;

            if (string.IsNullOrEmpty(dept))
            {
                pnlAcademics.Visible = false;
                return;
            }

            pnlAcademics.Visible = true;
            lblSelectedDept.Text = dept;

            List<string> courses = new List<string>();

            // Map Courses based on user selection
            switch (dept)
            {
                case "BSc IT":
                    courses = new List<string> { "Programming in C/C++/Java", "Web Development", "DBMS", "Data Structures", "Computer Networks", "Operating Systems", "Software Engineering" };
                    break;
                case "BSc DS":
                    courses = new List<string> { "Python", "Statistics", "Probability", "Linear Algebra", "Data Structures", "Data Visualization", "Machine Learning", "Artificial Intelligence", "Big Data Analytics", "Data Mining", "SQL & Databases" };
                    break;
                case "BSc CS":
                    courses = new List<string> { "Programming in C/C++/Java/Python", "Data Structures", "Design & Analysis of Algorithms", "Computer Org & Architecture", "Operating Systems", "DBMS", "Computer Networks", "Software Engineering" };
                    break;
            }

            lblCourseList.Text = string.Join(" &bull; ", courses);

            // Generate Timetable
            litTimetable.Text = GenerateTimetableHTML(courses);
        }

        private string GenerateTimetableHTML(List<string> courses)
        {
            // Simple generator: assigns random courses from their list to the 5 daily slots
            Random rnd = new Random();
            string[] days = { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday" };

            StringBuilder sb = new StringBuilder();
            sb.Append("<table class='timetable'>");
            sb.Append("<tr><th>Time / Day</th><th>Monday</th><th>Tuesday</th><th>Wednesday</th><th>Thursday</th><th>Friday</th></tr>");

            // Slot 1
            sb.Append("<tr><td>10:00 AM - 11:00 AM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            // Slot 2
            sb.Append("<tr><td>11:00 AM - 12:00 PM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            // Slot 3
            sb.Append("<tr><td>12:00 PM - 01:00 PM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            // LUNCH
            sb.Append("<tr class='lunch-break'><td>01:00 PM - 02:00 PM</td><td colspan='5'>LUNCH BREAK</td></tr>");

            // Slot 4
            sb.Append("<tr><td>02:00 PM - 03:00 PM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            // Slot 5
            sb.Append("<tr><td>03:00 PM - 04:00 PM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            sb.Append("</table>");
            return sb.ToString();
        }

        // --- INSERT NEW RECORD ---
        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    string query = "INSERT INTO Students (FullName, Email, DepartmentName, EnrollmentDate) VALUES (@FullName, @Email, @DepartmentName, @EnrollmentDate)";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@FullName", txtName.Text.Trim());
                        cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                        cmd.Parameters.AddWithValue("@DepartmentName", ddlDepartment.SelectedValue);
                        cmd.Parameters.AddWithValue("@EnrollmentDate", DateTime.Today);

                        conn.Open();
                        cmd.ExecuteNonQuery();

                        lblStatus.Text = "Student added successfully!";
                        lblStatus.ForeColor = System.Drawing.Color.Green;

                        txtName.Text = string.Empty;
                        txtEmail.Text = string.Empty;
                        ddlDepartment.SelectedIndex = 0;
                        pnlAcademics.Visible = false;

                        RefreshDashboard();
                        LoadStudentDropdown(); // Refresh the history dropdown
                    }
                }
            }
        }

        // --- MANAGE STUDENTS CRUD ---
        private void LoadStudents()
        {
            using (SqlConnection conn = new SqlConnection(connString))
            {
                string query = "SELECT StudentID, FullName, Email, DepartmentName, EnrollmentDate FROM Students ORDER BY StudentID DESC";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);
                        gvStudents.DataSource = dt;
                        gvStudents.DataBind();
                    }
                }
            }
        }

        protected void gvStudents_RowEditing(object sender, GridViewEditEventArgs e) { gvStudents.EditIndex = e.NewEditIndex; LoadStudents(); }
        protected void gvStudents_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e) { gvStudents.EditIndex = -1; LoadStudents(); }

        protected void gvStudents_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            int studentId = Convert.ToInt32(gvStudents.DataKeys[e.RowIndex].Value);
            TextBox txtEditName = (TextBox)gvStudents.Rows[e.RowIndex].Cells[1].Controls[0];
            TextBox txtEditEmail = (TextBox)gvStudents.Rows[e.RowIndex].Cells[2].Controls[0];

            using (SqlConnection conn = new SqlConnection(connString))
            {
                string query = "UPDATE Students SET FullName = @FullName, Email = @Email WHERE StudentID = @StudentID";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@FullName", txtEditName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Email", txtEditEmail.Text.Trim());
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            gvStudents.EditIndex = -1;
            RefreshDashboard();
            LoadStudentDropdown();
        }

        protected void gvStudents_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int studentId = Convert.ToInt32(gvStudents.DataKeys[e.RowIndex].Value);
            using (SqlConnection conn = new SqlConnection(connString))
            {
                // Delete child records first
                using (SqlCommand cmdAtt = new SqlCommand("DELETE FROM Attendance WHERE StudentID = @StudentID", conn))
                {
                    cmdAtt.Parameters.AddWithValue("@StudentID", studentId);
                    conn.Open();
                    cmdAtt.ExecuteNonQuery();
                }
                using (SqlCommand cmd = new SqlCommand("DELETE FROM Students WHERE StudentID = @StudentID", conn))
                {
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    cmd.ExecuteNonQuery();
                }
            }
            RefreshDashboard();
            LoadStudentDropdown();
        }

        // --- ATTENDANCE TRACKER ---
        protected void btnLoadRoster_Click(object sender, EventArgs e)
        {
            using (SqlConnection conn = new SqlConnection(connString))
            {
                using (SqlCommand cmd = new SqlCommand("SELECT StudentID, FullName, DepartmentName FROM Students ORDER BY FullName ASC", conn))
                {
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);
                        gvAttendance.DataSource = dt;
                        gvAttendance.DataBind();
                    }
                }
            }
        }

        protected void btnSaveAttendance_Click(object sender, EventArgs e)
        {
            if (gvAttendance.Rows.Count == 0) return;
            string selectedDate = txtAttendanceDate.Text;

            using (SqlConnection conn = new SqlConnection(connString))
            {
                conn.Open();
                foreach (GridViewRow row in gvAttendance.Rows)
                {
                    int studentId = Convert.ToInt32(gvAttendance.DataKeys[row.RowIndex].Value);
                    string status = ((RadioButtonList)row.FindControl("rblStatus")).SelectedValue;

                    // Delete existing record for this date to prevent duplicates, then insert
                    new SqlCommand($"DELETE FROM Attendance WHERE StudentID = {studentId} AND AttendanceDate = '{selectedDate}'", conn).ExecuteNonQuery();

                    string insertQuery = "INSERT INTO Attendance (StudentID, AttendanceDate, Status) VALUES (@ID, @Date, @Status)";
                    using (SqlCommand insertCmd = new SqlCommand(insertQuery, conn))
                    {
                        insertCmd.Parameters.AddWithValue("@ID", studentId);
                        insertCmd.Parameters.AddWithValue("@Date", selectedDate);
                        insertCmd.Parameters.AddWithValue("@Status", status);
                        insertCmd.ExecuteNonQuery();
                    }
                }
            }
            lblAttendanceStatus.Text = "Attendance Saved!";
            lblAttendanceStatus.ForeColor = System.Drawing.Color.Green;
            gvAttendance.DataSource = null; gvAttendance.DataBind();
        }

        // --- ADMIN ATTENDANCE HISTORY VIEW ---
        private void LoadStudentDropdown()
        {
            using (SqlConnection conn = new SqlConnection(connString))
            {
                using (SqlCommand cmd = new SqlCommand("SELECT StudentID, FullName + ' (' + DepartmentName + ')' AS DisplayName FROM Students ORDER BY FullName", conn))
                {
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);
                        ddlStudentHistory.DataSource = dt;
                        ddlStudentHistory.DataTextField = "DisplayName";
                        ddlStudentHistory.DataValueField = "StudentID";
                        ddlStudentHistory.DataBind();
                        ddlStudentHistory.Items.Insert(0, new ListItem("-- Select a Student --", ""));
                    }
                }
            }
        }

        protected void btnViewHistory_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlStudentHistory.SelectedValue)) return;

            using (SqlConnection conn = new SqlConnection(connString))
            {
                string query = "SELECT AttendanceDate, Status FROM Attendance WHERE StudentID = @StudentID ORDER BY AttendanceDate DESC";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@StudentID", ddlStudentHistory.SelectedValue);
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);
                        gvHistory.DataSource = dt;
                        gvHistory.DataBind();
                    }
                }
            }
        }
    }
}