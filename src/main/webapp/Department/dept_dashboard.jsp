<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
    // १. लॉगिन चेक
    if (session.getAttribute("isDeptLoggedIn") == null) {
        response.sendRedirect("dept_login.jsp");
        return;
    }

    // २. सेशनमधून लॉगिन झालेल्या डिपार्टमेंटचे नाव मिळवणे
    // टीप: खात्री करा की लॉगिन सर्व्हलेटमध्ये तुम्ही 'deptName' सेशनमध्ये सेट केलं आहे.
    String myDept = (String) session.getAttribute("deptName"); 
    String deptEmail = (String) session.getAttribute("email");
    String headName = (String) session.getAttribute("deptHead");

    // जर काही कारणाने सेशनमध्ये नाव नसेल तर सुरक्षिततेसाठी रिकामं न ठेवता डीफॉल्ट देणे
    if(myDept == null) myDept = "Unknown";
    if(headName == null) headName = "Officer";

    int totalAssigned = 0;
    int pendingTasks = 0;
    int completedTasks = 0;

    // ३. डेटाबेस मधून फक्त स्वतःच्या डिपार्टमेंटचा (myDept) डेटा मोजणे
    Connection con = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");

        // ✅ फक्त स्वतःच्या डिपार्टमेंटच्या (Electricity, Municipal, etc.) एकूण तक्रारी
        String sql1 = "SELECT COUNT(*) FROM complaints WHERE assigned_to = ?";
        PreparedStatement ps1 = con.prepareStatement(sql1);
        ps1.setString(1, myDept);
        ResultSet rs1 = ps1.executeQuery();
        if(rs1.next()) totalAssigned = rs1.getInt(1);

        // ✅ फक्त स्वतःच्या डिपार्टमेंटच्या प्रलंबित तक्रारी
        String sql2 = "SELECT COUNT(*) FROM complaints WHERE assigned_to = ? AND status IN ('Pending', 'In-Progress')";
        PreparedStatement ps2 = con.prepareStatement(sql2);
        ps2.setString(1, myDept);
        ResultSet rs2 = ps2.executeQuery();
        if(rs2.next()) pendingTasks = rs2.getInt(1);

        // ✅ फक्त स्वतःच्या डिपार्टमेंटच्या सोडवलेल्या तक्रारी
        String sql3 = "SELECT COUNT(*) FROM complaints WHERE assigned_to = ? AND status = 'Solved'";
        PreparedStatement ps3 = con.prepareStatement(sql3);
        ps3.setString(1, myDept);
        ResultSet rs3 = ps3.executeQuery();
        if(rs3.next()) completedTasks = rs3.getInt(1);

    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        if(con != null) try { con.close(); } catch(Exception ex) {}
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Dept Dashboard | SmartSupport AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@600&family=Plus+Jakarta+Sans:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root { --bg: #020617; --card: #0f172a; --accent: #fbbf24; --blue: #38bdf8; --green: #22c55e; }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        body { background: var(--bg); color: white; display: flex; min-height: 100vh; }
        
        .sidebar { width: 280px; background: var(--card); height: 100vh; position: fixed; padding: 30px 20px; border-right: 1px solid rgba(251, 191, 36, 0.1); }
        .sidebar h2 { font-family: 'Orbitron'; color: var(--accent); font-size: 20px; margin-bottom: 50px; text-align: center; }
        .nav-link { color: #94a3b8; text-decoration: none; padding: 15px 20px; border-radius: 12px; display: flex; align-items: center; gap: 12px; margin-bottom: 10px; transition: 0.3s; }
        .nav-link:hover, .nav-link.active { background: rgba(251, 191, 36, 0.1); color: var(--accent); }
        
        .main-content { flex: 1; margin-left: 280px; padding: 40px; }
        .header { margin-bottom: 40px; }
        .header h1 { font-family: 'Orbitron'; font-size: 28px; color: var(--accent); }
        .dept-badge { background: rgba(56, 189, 248, 0.1); color: var(--blue); padding: 5px 15px; border-radius: 50px; font-size: 13px; font-weight: 600; display: inline-block; margin-top: 10px; border: 1px solid rgba(56, 189, 248, 0.2); }

        .stats-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 25px; }
        .stat-card { background: var(--card); padding: 30px; border-radius: 20px; border: 1px solid rgba(255,255,255,0.05); position: relative; transition: 0.3s; }
        .stat-card:hover { transform: translateY(-5px); border-color: var(--blue); }
        .stat-card h3 { font-size: 14px; color: #94a3b8; text-transform: uppercase; letter-spacing: 1px; }
        .stat-card .count { font-size: 42px; font-weight: 800; margin-top: 15px; font-family: 'Orbitron'; }
        
        .blue { border-left: 5px solid var(--blue); }
        .yellow { border-left: 5px solid var(--accent); }
        .green { border-left: 5px solid var(--green); }
    </style>
</head>
<body>
    <div class="sidebar">
        <h2>DEPT_PORTAL</h2>
        <a href="dept_dashboard.jsp" class="nav-link active"><i class="fas fa-th-large"></i> Dashboard</a>
        <a href="dept_view_complaints.jsp" class="nav-link"><i class="fas fa-clipboard-list"></i> My Tasks</a>
        <a href="dept_view_solved.jsp" class="nav-link"><i class="fas fa-check-double"></i> Solved Cases</a>
        <a href="dept_logout.jsp" class="nav-link" style="margin-top: auto; color: #ef4444;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>WELCOME, <%= headName.toUpperCase() %></h1>
            <div class="dept-badge">
                <i class="fas fa-building"></i> <%= myDept.toUpperCase() %> DEPARTMENT
            </div>
            <p style="color: #64748b; margin-top: 10px;">Monitoring active cases for your jurisdiction.</p>
        </div>

        <div class="stats-grid">
            <div class="stat-card blue">
                <h3>Total Assigned to You</h3>
                <div class="count"><%= totalAssigned %></div>
                <i class="fas fa-folder-open" style="position: absolute; right: 20px; bottom: 20px; font-size: 30px; opacity: 0.1;"></i>
            </div>
            <div class="stat-card yellow">
                <h3>Current Pending</h3>
                <div class="count"><%= pendingTasks %></div>
                <i class="fas fa-clock" style="position: absolute; right: 20px; bottom: 20px; font-size: 30px; opacity: 0.1;"></i>
            </div>
            <div class="stat-card green">
                <h3>Successfully Solved</h3>
                <div class="count"><%= completedTasks %></div>
                <i class="fas fa-check-circle" style="position: absolute; right: 20px; bottom: 20px; font-size: 30px; opacity: 0.1;"></i>
            </div>
        </div>
    </div>
</body>
</html>