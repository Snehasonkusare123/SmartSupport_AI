<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if (session.getAttribute("isAdminLoggedIn") == null) {
        response.sendRedirect("admin_login.jsp");
        return;
    }

    int total = 0, newPending = 0, assignedCount = 0, solved = 0;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
        Statement st = con.createStatement();

        // 1. Total Tickets
        ResultSet rs1 = st.executeQuery("SELECT COUNT(*) FROM complaints");
        if(rs1.next()) total = rs1.getInt(1);

        // 2. New Pending (फक्त जे Pending आहेत)
        ResultSet rs2 = st.executeQuery("SELECT COUNT(*) FROM complaints WHERE status='Pending'");
        if(rs2.next()) newPending = rs2.getInt(1);

        // 3. Assigned Cases (जे In-Progress आहेत)
        ResultSet rs3 = st.executeQuery("SELECT COUNT(*) FROM complaints WHERE status='In-Progress'");
        if(rs3.next()) assignedCount = rs3.getInt(1);

        // 4. Solved History (जे Solved आहेत)
        ResultSet rs4 = st.executeQuery("SELECT COUNT(*) FROM complaints WHERE status='Solved'");
        if(rs4.next()) solved = rs4.getInt(1);

        con.close();
    } catch (Exception e) { e.printStackTrace(); }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Command Center | SmartSupport</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&family=Orbitron:wght@700;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
    <style>
        :root {
            --bg-dark: #020617; --card-bg: #0f172a; --accent-blue: #38bdf8;
            --accent-green: #22c55e; --accent-orange: #fbbf24; --accent-red: #ef4444; --text-main: #f1f5f9;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        body { background-color: var(--bg-dark); color: var(--text-main); display: flex; min-height: 100vh; overflow-x: hidden; position: relative; }

        body::before {
            content: ""; position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(rgba(2, 6, 23, 0.7), rgba(2, 6, 23, 0.8)), 
            url('<%= request.getContextPath() %>/images/Back.Admin.png') no-repeat center -420%;
            background-size: cover; z-index: -3;
        }
        body::after {
            content: ""; position: fixed; top: -50%; left: -50%; width: 200%; height: 200%;
            background: linear-gradient(45deg, #38bdf8, #22c55e, #fbbf24, #6366f1, #ec4899, #38bdf8);
            background-size: 400% 400%; animation: floatGlow 10s ease infinite alternate;
            z-index: -2; opacity: 0.15;
        }
        @keyframes floatGlow {
            0% { background-position: 0% 50%; transform: translateY(0px) rotate(0deg); }
            50% { background-position: 100% 50%; transform: translateY(-40px) rotate(2deg); }
            100% { background-position: 0% 50%; transform: translateY(0px) rotate(0deg); }
        }

        .sidebar { width: 280px; background: var(--card-bg); border-right: 1px solid rgba(255,255,255,0.1); padding: 30px 20px; display: flex; flex-direction: column; position: fixed; height: 100vh; z-index: 100; }
        .sidebar h2 { font-family: 'Orbitron', sans-serif; color: var(--accent-blue); font-size: 20px; margin-bottom: 40px; text-align: center; }
        .nav-link { color: #94a3b8; text-decoration: none; padding: 15px 20px; border-radius: 12px; margin-bottom: 10px; display: flex; align-items: center; gap: 12px; transition: 0.3s; }
        .nav-link:hover, .nav-link.active { background: rgba(56, 189, 248, 0.1); color: var(--accent-blue); }

        .main-content { flex: 1; margin-left: 280px; padding: 40px; position: relative; z-index: 1; }
        .stats-container { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 20px; margin-bottom: 40px; }
        .stat-card { background: var(--card-bg); padding: 25px; border-radius: 20px; display: flex; align-items: center; justify-content: space-between; border: 1px solid rgba(255,255,255,0.05); transition: 0.4s; }
        .stat-card:hover { transform: translateY(-5px); border-color: var(--accent-blue); box-shadow: 0 10px 30px rgba(0,0,0,0.5); }
        .stat-info p { font-size: 28px; font-weight: 800; }
        
        .icon-box { border-radius: 12px; }
        .blue-icon { background: rgba(56, 189, 248, 0.1); color: var(--accent-blue); }
        .red-icon { background: rgba(239, 68, 68, 0.1); color: var(--accent-red); }
        .orange-icon { background: rgba(251, 191, 36, 0.1); color: var(--accent-orange); }
        .green-icon { background: rgba(34, 197, 94, 0.1); color: var(--accent-green); }

        .dashboard-grid { display: grid; grid-template-columns: 2fr 1fr; gap: 25px; }
        .chart-card { background: var(--card-bg); padding: 30px; border-radius: 24px; border: 1px solid rgba(255,255,255,0.05); }

        .side-image-card {
            background: var(--card-bg); border-radius: 24px; overflow: hidden;
            border: 1px solid rgba(255,255,255,0.1); position: relative; min-height: 300px;
        }
        .side-image-card img { width: 100%; height: 100%; object-fit: cover; opacity: 0.8; }
        
        .img-overlay {
            position: absolute; bottom: 20px; left: 20px; z-index: 2;
        }
    </style>
</head>
<body>

    <aside class="sidebar">
        <h2>SmartSupport AI</h2>
        <a href="admin_dashboard.jsp" class="nav-link active"><i class="fas fa-th-large"></i> Dashboard</a>
        <a href="complaints_menu.jsp" class="nav-link"><i class="fas fa-clipboard-list"></i> Complaints Center</a>
        <a href="view_feedback.jsp" class="nav-link"><i class="fas fa-star"></i> Feedbacks</a>
        <a href="logout.jsp" class="nav-link" style="margin-top: auto; color: #ef4444;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

    <main class="main-content">
        <div class="header" style="margin-bottom: 40px;"><h1>System Overview 👋</h1></div>

        <div class="stats-container">
            <div class="stat-card">
                <div class="stat-info"><h3>Total Tickets</h3><p><%= total %></p></div>
                <div class="icon-box blue-icon" style="padding: 15px;"><i class="fas fa-database"></i></div>
            </div>
            <div class="stat-card">
                <div class="stat-info"><h3>New Pending</h3><p style="color: var(--accent-red);"><%= newPending %></p></div>
                <div class="icon-box red-icon" style="padding: 15px;"><i class="fas fa-exclamation-circle"></i></div>
            </div>
            <div class="stat-card">
                <div class="stat-info"><h3>Assigned Cases</h3><p style="color: var(--accent-orange);"><%= assignedCount %></p></div>
                <div class="icon-box orange-icon" style="padding: 15px;"><i class="fas fa-tasks"></i></div>
            </div>
            <div class="stat-card">
                <div class="stat-info"><h3>Solved History</h3><p style="color: var(--accent-green);"><%= solved %></p></div>
                <div class="icon-box green-icon" style="padding: 15px;"><i class="fas fa-check-double"></i></div>
            </div>
        </div>

        <div class="dashboard-grid">
            <div class="chart-card">
                <h3 style="margin-bottom: 20px; font-size: 16px; color: var(--accent-blue);">LIVE_STATUS_CHART</h3>
                <canvas id="modernChart" height="150"></canvas>
            </div>

            <div class="side-image-card">
                <img src="<%= request.getContextPath() %>/images/user_complent.png" alt="Cyber Support">
                <div class="img-overlay">
                    <p style="font-weight: 700; color: var(--accent-blue); font-family: 'Orbitron';">SMART SUPPORT AI</p>
                    <p style="font-size: 10px; color: #ccc;">SECURE ACCESS GRANTED</p>
                </div>
            </div>
        </div>
    </main>

    <script>
        const ctx = document.getElementById('modernChart').getContext('2d');
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: ['Total', 'Pending', 'In-Progress', 'Solved'],
                datasets: [{
                    data: [<%= total %>, <%= newPending %>, <%= assignedCount %>, <%= solved %>],
                    backgroundColor: [
                        'rgba(56, 189, 248, 0.4)', 
                        'rgba(239, 68, 68, 0.4)',  
                        'rgba(251, 191, 36, 0.4)', 
                        'rgba(34, 197, 94, 0.4)'   
                    ],
                    borderColor: ['#38bdf8', '#ef4444', '#fbbf24', '#22c55e'],
                    borderWidth: 2, borderRadius: 10
                }]
            },
            options: {
                responsive: true,
                plugins: { legend: { display: false } },
                scales: {
                    y: { 
                        beginAtZero: true, 
                        grid: { color: 'rgba(255,255,255,0.05)' }, 
                        ticks: { color: '#94a3b8', stepSize: 1 } 
                    },
                    x: { ticks: { color: '#94a3b8' } }
                }
            }
        });
    </script>
</body>
</html>