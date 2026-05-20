using System;
using System.Data.SqlClient;
using System.Configuration;

namespace StudentSystem
{
    public partial class Login : System.Web.UI.Page
    {
        string connString = ConfigurationManager.ConnectionStrings["StudentConn"].ConnectionString;

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string role = ddlRole.SelectedValue;
            string userIdentifier = txtUsername.Text.Trim();

            // FIX: Removed HashPassword() so it compares plain text just like your database
            string passwordText = txtPassword.Text.Trim();

            using (SqlConnection conn = new SqlConnection(connString))
            {
                if (role == "Admin")
                {
                    string query = "SELECT Username FROM Admins WHERE Username = @User AND PasswordHash = @Pass";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@User", userIdentifier);
                        cmd.Parameters.AddWithValue("@Pass", passwordText);

                        conn.Open();
                        var result = cmd.ExecuteScalar();
                        if (result != null)
                        {
                            Session["AdminUser"] = result.ToString();
                            Response.Redirect("Default.aspx");
                        }
                        else
                        {
                            lblMsg.Text = "Invalid Admin credentials.";
                        }
                    }
                }
                else if (role == "Student")
                {
                    // Students log in using their Email
                    string query = "SELECT StudentID, FullName FROM Students WHERE Email = @Email AND PasswordHash = @Pass";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@Email", userIdentifier);
                        cmd.Parameters.AddWithValue("@Pass", passwordText);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                Session["StudentID"] = reader["StudentID"].ToString();
                                Session["StudentName"] = reader["FullName"].ToString();
                                Response.Redirect("StudentPortal.aspx");
                            }
                            else
                            {
                                lblMsg.Text = "Invalid Student credentials.";
                            }
                        }
                    }
                }
            }
        }
    }
}