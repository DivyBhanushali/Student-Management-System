using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Collections.Generic;
using System.Text;

namespace StudentSystem
{
    public partial class StudentPortal : System.Web.UI.Page
    {
        string connString = ConfigurationManager.ConnectionStrings["StudentConn"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Security Check
            if (Session["StudentID"] == null)
            {
                Response.Redirect("Login.aspx"); // Or "StudentLogin.aspx" depending on what you named it
            }

            if (!IsPostBack)
            {
                string studentId = Session["StudentID"].ToString();
                LoadStudentData(studentId);
                LoadMyAttendance(studentId);
            }
        }

        private void LoadStudentData(string studentId)
        {
            string studentDepartment = "";

            using (SqlConnection conn = new SqlConnection(connString))
            {
                // 1. Load Profile (Using DepartmentName as built in the Admin phase)
                string profileQuery = @"SELECT StudentID, FullName, ISNULL(DepartmentName, 'Unassigned') as Department 
                                        FROM Students WHERE StudentID = @ID";

                using (SqlCommand cmd = new SqlCommand(profileQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@ID", studentId);
                    conn.Open();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            lblID.Text = reader["StudentID"].ToString();
                            lblName.Text = reader["FullName"].ToString();

                            studentDepartment = reader["Department"].ToString();
                            lblDept.Text = studentDepartment;
                        }
                    }
                    conn.Close();
                }

                // 2. Load Financial Info
                string financeQuery = @"SELECT SUM(TotalAmount) as Total, SUM(AmountPaid) as Paid, SUM(Balance) as Balance 
                                        FROM StudentFees WHERE StudentID = @ID";

                using (SqlCommand cmd = new SqlCommand(financeQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@ID", studentId);
                    conn.Open();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read() && reader["Total"] != DBNull.Value)
                        {
                            lblTotalFee.Text = Convert.ToDecimal(reader["Total"]).ToString("C");
                            lblPaidFee.Text = Convert.ToDecimal(reader["Paid"]).ToString("C");
                            lblBalance.Text = Convert.ToDecimal(reader["Balance"]).ToString("C");
                        }
                        else
                        {
                            lblTotalFee.Text = "$0.00"; lblPaidFee.Text = "$0.00"; lblBalance.Text = "$0.00";
                        }
                    }
                    conn.Close();
                }
            }

            // 3. Generate Academics & Timetable based on department
            GenerateAcademics(studentDepartment);
        }

        private void GenerateAcademics(string dept)
        {
            List<string> courses = new List<string>();

            // Map Courses based on user's department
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
                default:
                    litTimetable.Text = "<p style='color:red; font-weight:bold;'>No timetable available. Please ensure you are assigned to a valid department.</p>";
                    return;
            }

            // Generate HTML Tags for Enrolled Courses
            StringBuilder tagsHtml = new StringBuilder();
            foreach (string course in courses)
            {
                tagsHtml.Append($"<span class='course-tag'>{course}</span>");
            }
            litCourseTags.Text = tagsHtml.ToString();

            // Generate the Timetable
            Random rnd = new Random(123); // Seeded random keeps the schedule consistent for the student
            StringBuilder sb = new StringBuilder();

            sb.Append("<table class='timetable'>");
            sb.Append("<tr><th>Time / Day</th><th>Monday</th><th>Tuesday</th><th>Wednesday</th><th>Thursday</th><th>Friday</th></tr>");

            sb.Append("<tr><td>10:00 AM - 11:00 AM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            sb.Append("<tr><td>11:00 AM - 12:00 PM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            sb.Append("<tr><td>12:00 PM - 01:00 PM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            sb.Append("<tr class='lunch-break'><td>01:00 PM - 02:00 PM</td><td colspan='5'>LUNCH BREAK</td></tr>");

            sb.Append("<tr><td>02:00 PM - 03:00 PM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            sb.Append("<tr><td>03:00 PM - 04:00 PM</td>");
            for (int i = 0; i < 5; i++) sb.Append($"<td>{courses[rnd.Next(courses.Count)]}</td>");
            sb.Append("</tr>");

            sb.Append("</table>");
            litTimetable.Text = sb.ToString();
        }

        private void LoadMyAttendance(string studentId)
        {
            using (SqlConnection conn = new SqlConnection(connString))
            {
                // Fetch ONLY the logged-in student's records
                string query = "SELECT AttendanceDate, Status FROM Attendance WHERE StudentID = @StudentID ORDER BY AttendanceDate DESC";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);
                        gvMyAttendance.DataSource = dt;
                        gvMyAttendance.DataBind();
                    }
                }
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx"); // Redirect to your login screen
        }
    }
}