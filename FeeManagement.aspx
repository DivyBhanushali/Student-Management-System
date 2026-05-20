<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="FeeManagement.aspx.cs" Inherits="StudentSystem.FeeManagement" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Financial Management</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; padding: 20px; background-color: #f8f9fa; }
        .panel { background: white; padding: 25px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); max-width: 800px; margin: auto; }
        .form-group { margin-bottom: 15px; }
        .form-group input, .form-group select { padding: 8px; width: 100%; box-sizing: border-box; }
        .btn { background: #007bff; color: white; padding: 10px 15px; border: none; border-radius: 4px; cursor: pointer; }
        .btn-success { background: #28a745; }
        .grid { width: 100%; border-collapse: collapse; margin-top: 20px; }
        .grid th, .grid td { border: 1px solid #ddd; padding: 10px; text-align: left; }
        .grid th { background-color: #343a40; color: white; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="panel">
            <h2>Process Student Payments</h2>
            <hr />
            
            <div class="form-group">
                <label>Enter Student ID:</label>
                <asp:TextBox ID="txtSearchStudentID" runat="server" Width="200px"></asp:TextBox>
                <asp:Button ID="btnSearch" runat="server" Text="Search Records" CssClass="btn" OnClick="btnSearch_Click" CausesValidation="false" />
            </div>

            <asp:Label ID="lblStudentDetails" runat="server" Font-Bold="true" ForeColor="#17a2b8"></asp:Label>
            
            <asp:GridView ID="gvFees" runat="server" CssClass="grid" AutoGenerateColumns="False" DataKeyNames="FeeID">
                <Columns>
                    <asp:BoundField DataField="FeeID" HeaderText="Invoice ID" />
                    <asp:BoundField DataField="TotalAmount" HeaderText="Total Fee" DataFormatString="{0:C}" />
                    <asp:BoundField DataField="Balance" HeaderText="Balance Due" DataFormatString="{0:C}" />
                    <asp:BoundField DataField="DueDate" HeaderText="Due Date" DataFormatString="{0:MMM dd, yyyy}" />
                    <asp:BoundField DataField="Status" HeaderText="Status" />
                </Columns>
            </asp:GridView>

            <br />
            <div id="paymentSection" runat="server" visible="false">
                <h3>Record New Payment</h3>
                <div class="form-group">
                    <label>Invoice ID to Pay:</label>
                    <asp:TextBox ID="txtFeeID" runat="server"></asp:TextBox>
                </div>
                <div class="form-group">
                    <label>Payment Amount:</label>
                    <asp:TextBox ID="txtPaymentAmount" runat="server"></asp:TextBox>
                </div>
                <div class="form-group">
                    <label>Payment Method:</label>
                    <asp:DropDownList ID="ddlPaymentMethod" runat="server">
                        <asp:ListItem Text="Cash" Value="Cash"></asp:ListItem>
                        <asp:ListItem Text="Online Gateway (Simulated)" Value="Online"></asp:ListItem>
                        <asp:ListItem Text="Bank Transfer" Value="Bank Transfer"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <asp:Button ID="btnProcessPayment" runat="server" Text="Submit Payment" CssClass="btn btn-success" OnClick="btnProcessPayment_Click" />
                <br /><br />
                <asp:Label ID="lblPaymentStatus" runat="server" Font-Bold="true"></asp:Label>
            </div>
        </div>
    </form>
</body>
</html>