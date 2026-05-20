using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace StudentSystem
{
    public partial class FeeManagement : System.Web.UI.Page
    {
        string connString = ConfigurationManager.ConnectionStrings["StudentConn"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Optional: Add Session check here to ensure only Admins access this
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtSearchStudentID.Text)) return;

            int studentId;
            if (int.TryParse(txtSearchStudentID.Text, out studentId))
            {
                LoadStudentFinancials(studentId);
            }
        }

        private void LoadStudentFinancials(int studentId)
        {
            using (SqlConnection conn = new SqlConnection(connString))
            {
                // Fetch student info
                string nameQuery = "SELECT FullName FROM Students WHERE StudentID = @StudentID";
                using (SqlCommand cmd = new SqlCommand(nameQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    conn.Open();
                    object result = cmd.ExecuteScalar();
                    if (result != null)
                    {
                        lblStudentDetails.Text = $"Financial Records for: {result.ToString()}";
                        paymentSection.Visible = true;
                    }
                    else
                    {
                        lblStudentDetails.Text = "Student not found.";
                        paymentSection.Visible = false;
                        gvFees.DataSource = null;
                        gvFees.DataBind();
                        return;
                    }
                }

                // Fetch pending fees
                string feeQuery = "SELECT FeeID, TotalAmount, Balance, DueDate, Status FROM StudentFees WHERE StudentID = @StudentID";
                using (SqlCommand cmd = new SqlCommand(feeQuery, conn))
                {
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);
                        gvFees.DataSource = dt;
                        gvFees.DataBind();
                    }
                }
            }
        }

        protected void btnProcessPayment_Click(object sender, EventArgs e)
        {
            int feeId = Convert.ToInt32(txtFeeID.Text);
            decimal paymentAmount = Convert.ToDecimal(txtPaymentAmount.Text);
            string paymentMethod = ddlPaymentMethod.SelectedValue;
            string transactionRef = paymentMethod == "Online" ? "TXN" + DateTime.Now.Ticks.ToString() : "N/A";

            using (SqlConnection conn = new SqlConnection(connString))
            {
                conn.Open();
                // Begin a SQL Transaction to ensure financial data integrity
                SqlTransaction transaction = conn.BeginTransaction();

                try
                {
                    // 1. Insert the Payment Record
                    string insertPayment = "INSERT INTO Payments (FeeID, AmountPaid, PaymentMethod, TransactionReference) VALUES (@FeeID, @AmountPaid, @PaymentMethod, @TxnRef)";
                    using (SqlCommand cmdPayment = new SqlCommand(insertPayment, conn, transaction))
                    {
                        cmdPayment.Parameters.AddWithValue("@FeeID", feeId);
                        cmdPayment.Parameters.AddWithValue("@AmountPaid", paymentAmount);
                        cmdPayment.Parameters.AddWithValue("@PaymentMethod", paymentMethod);
                        cmdPayment.Parameters.AddWithValue("@TxnRef", transactionRef);
                        cmdPayment.ExecuteNonQuery();
                    }

                    // 2. Update the StudentFees table (AmountPaid and Status)
                    string updateFee = @"UPDATE StudentFees 
                                         SET AmountPaid = AmountPaid + @PaymentAmount,
                                             Status = CASE WHEN (TotalAmount - (AmountPaid + @PaymentAmount)) <= 0 THEN 'Paid' ELSE 'Partial' END
                                         WHERE FeeID = @FeeID";
                    using (SqlCommand cmdFee = new SqlCommand(updateFee, conn, transaction))
                    {
                        cmdFee.Parameters.AddWithValue("@PaymentAmount", paymentAmount);
                        cmdFee.Parameters.AddWithValue("@FeeID", feeId);
                        cmdFee.ExecuteNonQuery();
                    }

                    // Commit the transaction if both commands succeed
                    transaction.Commit();

                    lblPaymentStatus.Text = $"Payment of {paymentAmount:C} processed successfully! Ref: {transactionRef}";
                    lblPaymentStatus.ForeColor = System.Drawing.Color.Green;

                    // Refresh the grid
                    LoadStudentFinancials(Convert.ToInt32(txtSearchStudentID.Text));
                }
                catch (Exception ex)
                {
                    // Rollback the transaction if anything fails so money isn't lost
                    transaction.Rollback();
                    lblPaymentStatus.Text = "Transaction failed: " + ex.Message;
                    lblPaymentStatus.ForeColor = System.Drawing.Color.Red;
                }
            }
        }
    }
}