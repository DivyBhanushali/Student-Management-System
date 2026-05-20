<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="StudentSystem.Default" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Admin Dashboard - Student Management</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap" rel="stylesheet" />
    <style>
        /* Base Variables - DARK THEME WITH ORANGE ACCENTS */
        :root {
            --primary: #f97316;       /* Vibrant Orange */
            --primary-hover: #ea580c; /* Darker Orange */
            --danger: #ef4444;        /* Soft Red for Logout/Delete */
            --danger-hover: #dc2626;
            
            --dark: #020617;          /* Pitch black/navy for headers */
            --text-main: #f8fafc;     /* Off-white for reading text */
            --text-muted: #94a3b8;    /* Slate gray for secondary text */
            
            --bg-page: #0f172a;       /* Deep slate for the main background */
            --bg-card: #1e293b;       /* Slightly lighter slate for cards/panels */
            --border: #334155;        /* Subtle dark gray/blue borders */
        }
        
        body { font-family: 'Inter', sans-serif; background-color: var(--bg-page); color: var(--text-main); margin: 0; padding: 0; line-height: 1.6; }
        .container { max-width: 1200px; margin: 0 auto; padding: 20px; }
        
        /* Headers & Cards */
        .header { display: flex; justify-content: space-between; align-items: center; background: var(--dark); color: white; padding: 15px 30px; border-radius: 12px; margin-bottom: 25px; border: 1px solid var(--border); box-shadow: 0 4px 10px rgba(0,0,0,0.3); }
        .btn-logout { background: var(--danger); color: white; border: none; padding: 8px 16px; border-radius: 6px; font-weight: 600; cursor: pointer; transition: 0.2s; }
        .btn-logout:hover { background: var(--danger-hover); }
        
        .dashboard-cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 20px; margin-bottom: 25px; }
        .card { background: var(--bg-card); padding: 25px; border-radius: 12px; border: 1px solid var(--border); box-shadow: 0 4px 6px rgba(0,0,0,0.2); }
        .metric { font-size: 2.5rem; font-weight: 700; color: var(--primary); margin-top: 8px; line-height: 1; }
        
        /* Panels & Forms */
        .panel { background: var(--bg-card); padding: 25px; border-radius: 12px; border: 1px solid var(--border); margin-bottom: 25px; box-shadow: 0 4px 6px rgba(0,0,0,0.2); }
        .panel h3 { margin-top: 0; border-bottom: 2px solid var(--bg-page); padding-bottom: 12px; color: var(--text-main); }
        .quick-add-form { display: flex; flex-wrap: wrap; gap: 15px; align-items: flex-start; }
        .form-group { display: flex; flex-direction: column; flex: 1; min-width: 200px; margin-bottom: 10px; }
        
        /* Dark mode inputs with Orange focus */
        .form-group input, .form-group select { 
            padding: 12px 15px; 
            border: 1px solid var(--border); 
            border-radius: 6px; 
            font-family: inherit; 
            font-size: 0.95rem; 
            background-color: var(--bg-page); 
            color: var(--text-main); 
            color-scheme: dark; 
            transition: 0.2s;
        }
        .form-group input:focus, .form-group select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(249, 115, 22, 0.2); /* Orange glow */
        }
        
        .btn-submit { background: var(--primary); color: white; padding: 10px 20px; height: 46px; border: none; border-radius: 6px; font-weight: 600; cursor: pointer; transition: 0.2s; font-size: 1rem; }
        .btn-submit:hover { background: var(--primary-hover); }
        
        /* Grids & Tables */
        .grid-container { overflow-x: auto; margin-top: 15px; }
        .grid-view { width: 100%; border-collapse: collapse; font-size: 0.95rem; }
        .grid-view th { background-color: var(--dark); color: var(--text-muted); padding: 14px; text-align: left; border-bottom: 1px solid var(--border); border-top: 1px solid var(--border); font-weight: 600; text-transform: uppercase; font-size: 0.85rem; letter-spacing: 0.5px; }
        .grid-view td { padding: 14px; border-bottom: 1px solid var(--border); color: var(--text-main); }
        .grid-view tr:hover td { background-color: #334155; }
        .grid-view td a { color: var(--primary); text-decoration: none; font-weight: 600; margin-right: 10px; }
        .grid-view td a:hover { text-decoration: underline; color: var(--primary-hover); }
        
        /* Academic Specific */
        .course-list { background: #334155; padding: 15px; border-radius: 8px; border: 1px solid var(--border); margin-top: 15px; font-size: 0.95rem; color: var(--text-main); }
        .timetable { width: 100%; border-collapse: collapse; margin-top: 15px; text-align: center; font-size: 0.9rem; }
        .timetable th { background: var(--dark); color: white; padding: 12px; border: 1px solid var(--border); }
        .timetable td { padding: 12px; border: 1px solid var(--border); color: var(--text-main); }
        .lunch-break { background: var(--bg-page); font-weight: bold; color: var(--text-muted); letter-spacing: 2px; }
        
        /* Date Picker & Radio Buttons */
        input[type="date"] { padding: 10px 12px; border: 1px solid var(--border); border-radius: 6px; font-family: inherit; background: var(--bg-page); color: var(--text-main); color-scheme: dark; }
        input[type="date"]:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 3px rgba(249, 115, 22, 0.2); }
        .radio-list td { padding: 0 10px 0 0; border: none !important; }
        .radio-list td:hover { background-color: transparent !important; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
        <div class="container">
            
            <div class="header">
                <h2>Admin Dashboard</h2>
                <div>
                    <asp:Label ID="lblSessionInfo" runat="server" style="margin-right: 15px; color: #cbd5e1;"></asp:Label>
                    <asp:Button ID="btnLogout" runat="server" Text="Log Out" CssClass="btn-logout" OnClick="btnLogout_Click" CausesValidation="false" />
                </div>
            </div>

            <div class="panel">
                <h3>1. Student Registration & Academic Mapping</h3>
                
                <asp:UpdatePanel ID="UpdatePanelReg" runat="server">
                    <ContentTemplate>
                        <div class="quick-add-form">
                            <div class="form-group">
                                <asp:TextBox ID="txtName" runat="server" placeholder="Full Name"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ErrorMessage="Required" ForeColor="#ef4444" ValidationGroup="Add" Display="Dynamic"></asp:RequiredFieldValidator>
                            </div>
                            
                            <div class="form-group">
                                <asp:TextBox ID="txtEmail" runat="server" placeholder="Email Address"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Required" ForeColor="#ef4444" ValidationGroup="Add" Display="Dynamic"></asp:RequiredFieldValidator>
                            </div>

                            <div class="form-group">
                                <asp:DropDownList ID="ddlDepartment" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlDepartment_SelectedIndexChanged">
                                    <asp:ListItem Text="-- Select Department --" Value=""></asp:ListItem>
                                    <asp:ListItem Text="BSc IT" Value="BSc IT"></asp:ListItem>
                                    <asp:ListItem Text="BSc DS" Value="BSc DS"></asp:ListItem>
                                    <asp:ListItem Text="BSc CS" Value="BSc CS"></asp:ListItem>
                                </asp:DropDownList>
                                <asp:RequiredFieldValidator ID="rfvDept" runat="server" ControlToValidate="ddlDepartment" ErrorMessage="Required" ForeColor="#ef4444" ValidationGroup="Add" Display="Dynamic"></asp:RequiredFieldValidator>
                            </div>
                            
                            <asp:Button ID="btnSubmit" runat="server" Text="+ Register Student" CssClass="btn-submit" OnClick="btnSubmit_Click" ValidationGroup="Add" />
                        </div>

                        <asp:Panel ID="pnlAcademics" runat="server" Visible="false">
                            <div class="course-list">
                                <strong style="color: var(--primary);">Enrolled Courses for <asp:Label ID="lblSelectedDept" runat="server"></asp:Label>:</strong><br />
                                <asp:Label ID="lblCourseList" runat="server"></asp:Label>
                            </div>
                            <h4 style="margin-top:20px; margin-bottom:10px; color: var(--text-main);">Generated Weekly Timetable</h4>
                            <asp:Literal ID="litTimetable" runat="server"></asp:Literal>
                        </asp:Panel>

                        <asp:Label ID="lblStatus" runat="server" style="display:block; margin-top: 15px; font-weight: bold;"></asp:Label>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>

            <div class="panel">
                <h3>2. Manage Student Records</h3>
                <div class="grid-container">
                    <asp:GridView ID="gvStudents" runat="server" CssClass="grid-view" AutoGenerateColumns="False" DataKeyNames="StudentID" GridLines="None"
                        OnRowEditing="gvStudents_RowEditing" OnRowUpdating="gvStudents_RowUpdating" OnRowCancelingEdit="gvStudents_RowCancelingEdit" OnRowDeleting="gvStudents_RowDeleting" CausesValidation="false">
                        <Columns>
                            <asp:BoundField DataField="StudentID" HeaderText="ID" ReadOnly="True" />
                            <asp:BoundField DataField="FullName" HeaderText="Name" />
                            <asp:BoundField DataField="Email" HeaderText="Email" />
                            <asp:BoundField DataField="DepartmentName" HeaderText="Department" ReadOnly="True" />
                            <asp:CommandField ShowEditButton="True" ShowDeleteButton="True" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>

            <div class="panel">
                <h3>3. Daily Attendance Tracker</h3>
                <div style="display: flex; gap: 15px; margin-bottom: 20px; align-items: center;">
                    <asp:TextBox ID="txtAttendanceDate" runat="server" TextMode="Date"></asp:TextBox>
                    <asp:Button ID="btnLoadRoster" runat="server" Text="Load Roster" CssClass="btn-submit" OnClick="btnLoadRoster_Click" CausesValidation="false" style="height: auto; padding: 10px 15px;" />
                </div>
                <div class="grid-container">
                    <asp:GridView ID="gvAttendance" runat="server" CssClass="grid-view" AutoGenerateColumns="False" DataKeyNames="StudentID" GridLines="None">
                        <Columns>
                            <asp:BoundField DataField="FullName" HeaderText="Student Name" />
                            <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <asp:RadioButtonList ID="rblStatus" runat="server" RepeatDirection="Horizontal" CssClass="radio-list">
                                        <asp:ListItem Text="Present" Value="Present" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="Absent" Value="Absent"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
                <asp:Button ID="btnSaveAttendance" runat="server" Text="Save Attendance" CssClass="btn-submit" style="margin-top: 15px;" OnClick="btnSaveAttendance_Click" CausesValidation="false" />
                <asp:Label ID="lblAttendanceStatus" runat="server" style="margin-left: 15px; font-weight: bold;"></asp:Label>
            </div>

            <div class="panel">
                <h3>4. View Student Attendance History</h3>
                <div style="display: flex; gap: 15px; margin-bottom: 20px; align-items: center;">
                    <asp:DropDownList ID="ddlStudentHistory" runat="server" style="padding: 10px; width: 300px; border-radius: 6px; background: var(--bg-page); color: var(--text-main); border: 1px solid var(--border);"></asp:DropDownList>
                    <asp:Button ID="btnViewHistory" runat="server" Text="View History" CssClass="btn-submit" OnClick="btnViewHistory_Click" CausesValidation="false" style="background-color: var(--dark); border: 1px solid var(--border);" />
                </div>
                
                <div class="grid-container">
                    <asp:GridView ID="gvHistory" runat="server" CssClass="grid-view" AutoGenerateColumns="False" EmptyDataText="No attendance records found for this student." GridLines="None">
                        <Columns>
                            <asp:BoundField DataField="AttendanceDate" HeaderText="Date" DataFormatString="{0:MMM dd, yyyy}" />
                            <asp:BoundField DataField="Status" HeaderText="Status" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>

        </div>
    </form>
</body>
</html>