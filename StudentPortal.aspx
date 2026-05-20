<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="StudentPortal.aspx.cs" Inherits="StudentSystem.StudentPortal" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>My Student Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap" rel="stylesheet" />
    <style>
        /* Base Variables - DARK THEME WITH ORANGE ACCENTS */
        :root {
            --primary: #f97316;       /* Vibrant Orange */
            --primary-hover: #ea580c; /* Darker Orange */
            --success: #10b981;       /* Green for positive balances/status */
            --danger: #ef4444;        /* Soft Red for Logout/Debt */
            --danger-hover: #dc2626;
            
            --dark: #020617;          /* Pitch black/navy for headers */
            --text-main: #f8fafc;     /* Off-white for reading text */
            --text-muted: #94a3b8;    /* Slate gray for secondary text */
            
            --bg-page: #0f172a;       /* Deep slate for the main background */
            --bg-card: #1e293b;       /* Slightly lighter slate for cards/panels */
            --border: #334155;        /* Subtle dark gray/blue borders */
        }

        /* Base Styles */
        body { font-family: 'Inter', sans-serif; background-color: var(--bg-page); color: var(--text-main); margin: 0; padding: 20px; }
        .container { max-width: 1100px; margin: auto; }
        
        /* Header */
        .header { background: var(--dark); color: white; padding: 20px 30px; border-radius: 12px; display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; box-shadow: 0 4px 10px rgba(0,0,0,0.3); border: 1px solid var(--border); }
        .header h2 { margin: 0; font-size: 1.5rem; letter-spacing: 0.5px; }
        .btn-logout { background: var(--danger); color: white; border: none; padding: 10px 20px; border-radius: 6px; font-weight: 600; cursor: pointer; transition: 0.2s; }
        .btn-logout:hover { background: var(--danger-hover); }

        /* Layout & Cards */
        .grid-layout { display: grid; grid-template-columns: 1fr 1fr; gap: 25px; }
        .card { background: var(--bg-card); padding: 25px; border-radius: 12px; box-shadow: 0 4px 6px rgba(0,0,0,0.2); border: 1px solid var(--border); }
        .card.full-width { grid-column: 1 / -1; } /* Spans both columns */
        .card h3 { border-bottom: 2px solid var(--bg-page); padding-bottom: 12px; margin-top: 0; color: var(--text-main); font-size: 1.2rem; }
        
        /* Profile Info Rows */
        .info-row { display: flex; justify-content: space-between; padding: 12px 0; border-bottom: 1px solid var(--border); font-size: 0.95rem; }
        .info-row:last-child { border-bottom: none; }
        .info-label { font-weight: 600; color: var(--text-muted); }
        .info-value { color: var(--text-main); font-weight: 600; text-align: right; }

        /* Course Tags - Adapted for Dark Theme */
        .tag-container { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 15px; margin-bottom: 20px; }
        .course-tag { background: #334155; color: var(--primary); padding: 6px 14px; border-radius: 20px; font-size: 0.85rem; font-weight: 700; border: 1px solid #475569; }

        /* Timetable Styling */
        .timetable { width: 100%; border-collapse: collapse; text-align: center; font-size: 0.9rem; }
        .timetable th { background: var(--dark); color: white; padding: 12px; font-weight: 600; border: 1px solid var(--border); }
        .timetable td { padding: 12px; border: 1px solid var(--border); color: var(--text-main); }
        .lunch-break { background: var(--bg-page); font-weight: 700; color: var(--text-muted); letter-spacing: 2px; }

        /* GridView Styling (For Attendance) */
        .grid-view { width: 100%; border-collapse: collapse; font-size: 0.95rem; margin-top: 10px; }
        .grid-view th { background-color: var(--dark); color: var(--text-muted); padding: 14px; text-align: left; border-bottom: 1px solid var(--border); border-top: 1px solid var(--border); font-weight: 600; text-transform: uppercase; font-size: 0.85rem; letter-spacing: 0.5px; }
        .grid-view td { padding: 14px; border-bottom: 1px solid var(--border); color: var(--text-main); }
        .grid-view tr:hover td { background-color: #334155; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            
            <div class="header">
                <h2>My Student Portal</h2>
                <asp:Button ID="btnLogout" runat="server" Text="Log Out" CssClass="btn-logout" OnClick="btnLogout_Click" />
            </div>

            <div class="grid-layout">
                
                <div class="card">
                    <h3>Academic Profile</h3>
                    <div class="info-row"><span class="info-label">Student ID:</span> <asp:Label ID="lblID" runat="server" CssClass="info-value"></asp:Label></div>
                    <div class="info-row"><span class="info-label">Full Name:</span> <asp:Label ID="lblName" runat="server" CssClass="info-value"></asp:Label></div>
                    <div class="info-row"><span class="info-label">Department:</span> <asp:Label ID="lblDept" runat="server" CssClass="info-value"></asp:Label></div>
                    <div class="info-row"><span class="info-label">Status:</span> <span class="info-value" style="color: var(--success);">Active</span></div>
                </div>

                <div class="card">
                    <h3>Fee Summary</h3>
                    <div class="info-row"><span class="info-label">Total Fees:</span> <asp:Label ID="lblTotalFee" runat="server" CssClass="info-value"></asp:Label></div>
                    <div class="info-row"><span class="info-label">Amount Paid:</span> <asp:Label ID="lblPaidFee" runat="server" CssClass="info-value" style="color: var(--success);"></asp:Label></div>
                    <div class="info-row"><span class="info-label">Remaining Balance:</span> <asp:Label ID="lblBalance" runat="server" CssClass="info-value" style="color: var(--danger);"></asp:Label></div>
                </div>

                <div class="card full-width">
                    <h3>My Weekly Timetable</h3>
                    
                    <div class="tag-container">
                        <asp:Literal ID="litCourseTags" runat="server"></asp:Literal>
                    </div>
                    
                    <div style="overflow-x: auto;">
                        <asp:Literal ID="litTimetable" runat="server"></asp:Literal>
                    </div>
                </div>
                
                <div class="card full-width">
                    <h3>My Attendance History</h3>
                    <div style="max-height: 300px; overflow-y: auto;">
                        <asp:GridView ID="gvMyAttendance" runat="server" CssClass="grid-view" GridLines="None"
                            AutoGenerateColumns="False" EmptyDataText="No attendance records found yet.">
                            <Columns>
                                <asp:BoundField DataField="AttendanceDate" HeaderText="Date" DataFormatString="{0:MMM dd, yyyy}" ItemStyle-Width="50%" />
                                <asp:BoundField DataField="Status" HeaderText="Status" ItemStyle-Width="50%" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>

            </div>
        </div>
    </form>
</body>
</html>