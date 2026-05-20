<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="StudentSystem.Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>System Login</title>
    <style>
     body { 
    font-family: 'Inter', sans-serif; 
    background-color: #0f172a; /* Deep dark slate background */
    color: #f8fafc; /* Off-white text for readability */
    display: flex; 
    justify-content: center; 
    align-items: center; 
    height: 100vh; 
    margin: 0; 
}

.auth-box { 
    background: #1e293b; /* Slightly lighter box to stand out from background */
    padding: 40px; 
    border-radius: 12px; 
    box-shadow: 0 10px 25px rgba(0,0,0,0.5); /* Stronger shadow for dark mode */
    width: 100%; 
    max-width: 350px; 
    border: 1px solid #334155; /* Subtle border */
}

.form-group { 
    margin-bottom: 20px; 
}

.form-group label { 
    display: block; 
    margin-bottom: 5px; 
    font-weight: 600; 
    color: #cbd5e1; /* Light gray text for labels */
}

.form-group input, 
.form-group select { 
    width: 100%; 
    padding: 10px; 
    border: 1px solid #334155; 
    border-radius: 6px; 
    box-sizing: border-box; 
    background-color: #0f172a; /* Dark background for inputs */
    color: #f8fafc; /* White text when typing */
    color-scheme: dark; /* Makes the dropdown arrow white */
    transition: 0.2s;
}

/* Adds an orange outline when clicking on the text boxes */
.form-group input:focus, 
.form-group select:focus {
    outline: none;
    border-color: #f97316;
}

.btn-login { 
    background: #f97316; /* Vibrant Orange */
    color: white; 
    width: 100%; 
    padding: 12px; 
    border: none; 
    border-radius: 6px; 
    font-weight: bold; 
    cursor: pointer; 
    transition: 0.2s;
}

.btn-login:hover { 
    background: #ea580c; /* Slightly darker orange on hover */
}

.error { 
    color: #ef4444; /* Bright red for visibility */
    margin-top: 10px; 
    display: block; 
    text-align: center; 
}
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="auth-box">
            <h2 style="text-align: center; margin-top: 0;">Portal Login</h2>
            
            <div class="form-group">
                <label>Login As:</label>
                <asp:DropDownList ID="ddlRole" runat="server">
                    <asp:ListItem Text="Student" Value="Student"></asp:ListItem>
                    <asp:ListItem Text="Administrator" Value="Admin"></asp:ListItem>
                </asp:DropDownList>
            </div>

            <div class="form-group">
                <label>Email / Username:</label>
                <asp:TextBox ID="txtUsername" runat="server" placeholder="Enter email or username"></asp:TextBox>
            </div>

            <div class="form-group">
                <label>Password:</label>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Enter password"></asp:TextBox>
            </div>

            <asp:Button ID="btnLogin" runat="server" Text="Sign In" CssClass="btn-login" OnClick="btnLogin_Click" />
            <asp:Label ID="lblMsg" runat="server" CssClass="error"></asp:Label>
            
            <div style="text-align: center; margin-top: 15px;">
                <a href="Register.aspx" style="color: #4361ee; text-decoration: none;">Create a new account</a>
            </div>
        </div>
    </form>
</body>
</html>