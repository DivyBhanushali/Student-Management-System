<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="StudentSystem.Register" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Create Account</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet" />
    <style>
       body { 
    font-family: 'Inter', sans-serif; 
    background-color: #0f172a; /* Deep dark slate background */
    display: flex; 
    justify-content: center; 
    align-items: center; 
    height: 100vh; 
    margin: 0; 
    color: #f8fafc; /* Off-white text for readability */
}

.register-container { 
    background: #1e293b; /* Slightly lighter box */
    padding: 40px; 
    border-radius: 12px; 
    box-shadow: 0 10px 25px rgba(0,0,0,0.5); /* Stronger shadow for depth */
    width: 100%; 
    max-width: 450px; 
    border: 1px solid #334155; /* Subtle border */
}

.header-text { text-align: center; margin-bottom: 25px; }
.header-text h2 { margin: 0 0 10px 0; color: #f8fafc; font-size: 1.8rem; }
.header-text p { margin: 0; color: #94a3b8; font-size: 0.95rem; }

.form-group { margin-bottom: 20px; }

.form-group label { 
    display: block; 
    margin-bottom: 8px; 
    font-weight: 600; 
    color: #cbd5e1; /* Light gray text for labels */
    font-size: 0.95rem; 
}

.form-group input, 
.form-group select { 
    width: 100%; 
    padding: 12px 15px; 
    border: 1px solid #334155; 
    border-radius: 6px; 
    font-family: inherit; 
    font-size: 1rem; 
    color: #f8fafc; /* White text when typing */
    background-color: #0f172a; /* Dark background for inputs */
    box-sizing: border-box; 
    transition: all 0.2s; 
    color-scheme: dark; /* Makes native dropdown arrows light */
}

/* Orange focus highlight for inputs */
.form-group input:focus, 
.form-group select:focus { 
    outline: none; 
    border-color: #f97316; 
    background-color: #1e293b; 
    box-shadow: 0 0 0 3px rgba(249, 115, 22, 0.25); 
}

.btn-register { 
    width: 100%; 
    background: #f97316; /* Vibrant Orange */
    color: white; 
    border: none; 
    padding: 14px; 
    border-radius: 6px; 
    font-weight: 600; 
    font-size: 1rem; 
    cursor: pointer; 
    transition: background 0.2s; 
    margin-top: 10px; 
}

.btn-register:hover { 
    background: #ea580c; /* Darker orange on hover */
}

.footer-link { text-align: center; margin-top: 25px; font-size: 0.95rem; }

.footer-link a { 
    color: #f97316; /* Orange link */
    text-decoration: none; 
    font-weight: 600; 
}

.footer-link a:hover { text-decoration: underline; }

.error-msg { color: #ef4444; font-size: 0.85rem; font-weight: 600; margin-top: 5px; display: block; }
.status-msg { text-align: center; font-weight: 600; margin-top: 15px; display: block; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
        
        <div class="register-container">
            <div class="header-text">
                <h2>Create Account</h2>
                <p>Register as a student or system administrator.</p>
            </div>

            <asp:UpdatePanel ID="UpdatePanel1" runat="server">
                <ContentTemplate>
                    
                    <div class="form-group">
                        <label>Register As:</label>
                        <asp:DropDownList ID="ddlRole" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlRole_SelectedIndexChanged">
                            <asp:ListItem Text="Student" Value="Student"></asp:ListItem>
                            <asp:ListItem Text="System Administrator" Value="Admin"></asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <asp:Panel ID="pnlStudentFields" runat="server">
                        <div class="form-group">
                            <label>Full Name (Students Only):</label>
                            <asp:TextBox ID="txtFullName" runat="server" placeholder="e.g. Divy"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtFullName" 
                                ErrorMessage="Full Name is required" CssClass="error-msg" Display="Dynamic"></asp:RequiredFieldValidator>
                        </div>

                        <div class="form-group">
                            <label>Department (Students Only):</label>
                            <asp:DropDownList ID="ddlDepartment" runat="server">
                                <asp:ListItem Text="-- Select Department --" Value=""></asp:ListItem>
                                <asp:ListItem Text="BSc IT" Value="BSc IT"></asp:ListItem>
                                <asp:ListItem Text="BSc DS" Value="BSc DS"></asp:ListItem>
                                <asp:ListItem Text="BSc CS" Value="BSc CS"></asp:ListItem>
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvDept" runat="server" ControlToValidate="ddlDepartment" 
                                ErrorMessage="Please select a department" CssClass="error-msg" Display="Dynamic"></asp:RequiredFieldValidator>
                        </div>
                    </asp:Panel>

                    <div class="form-group">
                        <label>Email / Username (Required):</label>
                        <asp:TextBox ID="txtEmail" runat="server" placeholder="Email for students, Username for admins"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" 
                            ErrorMessage="This field is required" CssClass="error-msg" Display="Dynamic"></asp:RequiredFieldValidator>
                    </div>

                    <div class="form-group">
                        <label>Password (Required):</label>
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Create a secure password"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword" 
                            ErrorMessage="Password is required" CssClass="error-msg" Display="Dynamic"></asp:RequiredFieldValidator>
                    </div>

                    <asp:Button ID="btnRegister" runat="server" Text="Create Account" CssClass="btn-register" OnClick="btnRegister_Click" />
                    <asp:Label ID="lblStatus" runat="server" CssClass="status-msg"></asp:Label>

                </ContentTemplate>
            </asp:UpdatePanel>

            <div class="footer-link">
                Already have an account? <a href="Login.aspx">Sign in here.</a>
            </div>
        </div>
    </form>
</body>
</html>