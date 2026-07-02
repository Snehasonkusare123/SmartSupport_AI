<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String myDept = (String) session.getAttribute("deptName");
    if (myDept == null) { response.sendRedirect("dept_login.jsp"); return; }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Solved Cases | Dept Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@600&family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root { --bg: #020617; --card: #0f172a; --accent: #fbbf24; --blue: #38bdf8; --green: #22c55e; }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        body { background: var(--bg); color: white; display: flex; }
        
        .sidebar { width: 280px; background: var(--card); height: 100vh; position: fixed; padding: 30px 20px; border-right: 1px solid rgba(34, 197, 94, 0.1); }
        .sidebar h2 { font-family: 'Orbitron'; color: var(--green); font-size: 20px; margin-bottom: 50px; text-align: center; }
        .nav-link { color: #94a3b8; text-decoration: none; padding: 15px 20px; border-radius: 12px; display: flex; align-items: center; gap: 12px; margin-bottom: 10px; transition: 0.3s; }
        .nav-link.active { background: rgba(34, 197, 94, 0.1); color: var(--green); }

        .main-content { flex: 1; margin-left: 280px; padding: 40px; }
        h1 { font-family: 'Orbitron'; color: var(--green); margin-bottom: 30px; font-size: 24px; }

        .history-card { background: var(--card); border-radius: 20px; padding: 25px; margin-bottom: 20px; border: 1px solid rgba(34, 197, 94, 0.1); display: grid; grid-template-columns: 80px 1.5fr 2fr 120px; align-items: center; gap: 20px; }
        .id-badge { background: rgba(56, 189, 248, 0.1); color: var(--blue); padding: 10px; border-radius: 12px; text-align: center; font-weight: 800; font-size: 14px; }
        .res-text { font-size: 13px; color: #cbd5e1; line-height: 1.5; border-left: 3px solid var(--green); padding-left: 15px; }
        .proof-img { width: 100px; height: 70px; border-radius: 12px; object-fit: cover; border: 2px solid var(--green); cursor: pointer; transition: 0.3s; }
        .proof-img:hover { transform: scale(1.1); }
        .date { font-size: 11px; color: #64748b; text-align: right; }
    </style>
</head>
<body>
    <div class="sidebar">
        <h2>DEPT_PORTAL</h2>
        <a href="dept_dashboard.jsp" class="nav-link"><i class="fas fa-th-large"></i> Dashboard</a>
        <a href="dept_view_complaints.jsp" class="nav-link"><i class="fas fa-clipboard-list"></i> My Tasks</a>
        <a href="dept_view_solved.jsp" class="nav-link active"><i class="fas fa-check-double"></i> Solved Cases</a>
        <a href="dept_logout.jsp" class="nav-link" style="margin-top: auto; color: #ef4444;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>

    <div class="main-content">
        <h1>COMPLETED_HISTORY</h1>
        <div class="history-list">
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
                    String sql = "SELECT * FROM complaints WHERE assigned_to=? AND status='Solved' ORDER BY updated_at DESC";
                    PreparedStatement ps = con.prepareStatement(sql);
                    ps.setString(1, myDept);
                    ResultSet rs = ps.executeQuery();
                    while(rs.next()){
            %>
            <div class="history-card">
                <div class="id-badge">#<%= rs.getInt("id") %></div>
                <div>
                    <h4 style="color: var(--blue); margin-bottom: 5px;"><%= rs.getString("category") %></h4>
                    <p style="font-size: 12px; color: #64748b;">User: <%= rs.getString("user_email") %></p>
                </div>
                <div class="res-text">
                    <strong style="color: var(--green); font-size: 11px; text-transform: uppercase;">Work Done:</strong><br>
                    <%= rs.getString("resolution_desc") %>
                </div>
                <div style="text-align: center;">
                    <img src="<%= request.getContextPath() %>/uploads/<%= rs.getString("resolution_photo") %>" class="proof-img" onerror="this.src='../assets/no-img.png'">
                    <div class="date"><%= rs.getTimestamp("updated_at") %></div>
                </div>
            </div>
            <% } con.close(); } catch(Exception e) { out.println(e.getMessage()); } %>
        </div>
    </div>
</body>
</html>