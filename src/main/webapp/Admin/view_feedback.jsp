<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if (session.getAttribute("isAdminLoggedIn") == null) {
        response.sendRedirect("admin_login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>User Feedbacks | Admin Terminal</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
            --bg-dark: #020617;
            --card-bg: #0f172a;
            --accent-blue: #38bdf8;
            --accent-yellow: #fbbf24;
            --text-main: #f1f5f9;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }

        body {
            background-color: var(--bg-dark);
            color: var(--text-main);
            display: flex;
            min-height: 100vh;
            overflow-x: hidden;
            position: relative;
        }

        /* --- Tuza Original Rainbow Glow & Background --- */
        body::before {
            content: ""; position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(rgba(2, 6, 23, 0.7), rgba(2, 6, 23, 0.8)), 
                        url('<%= request.getContextPath() %>/images/admin2.jpg') no-repeat center center;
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

        /* --- Sidebar --- */
        .sidebar {
            width: 280px; background: var(--card-bg); border-right: 1px solid rgba(255,255,255,0.1);
            padding: 30px 20px; display: flex; flex-direction: column; position: fixed; height: 100vh; z-index: 100;
        }
        .sidebar h2 { font-family: 'Orbitron', sans-serif; color: var(--accent-blue); font-size: 20px; margin-bottom: 40px; text-align: center; }
        .nav-link { color: #94a3b8; text-decoration: none; padding: 15px 20px; border-radius: 12px; margin-bottom: 10px; display: flex; align-items: center; gap: 12px; transition: 0.3s; }
        .nav-link:hover, .nav-link.active { background: rgba(56, 189, 248, 0.1); color: var(--accent-blue); }

        /* --- Main Content --- */
        .main-content { flex: 1; margin-left: 280px; padding: 40px; position: relative; z-index: 1; }
        .header { margin-bottom: 40px; }
        .header h1 { font-size: 28px; color: white; font-family: 'Orbitron', sans-serif; margin-bottom: 5px; }
        .header p { color: #94a3b8; font-size: 14px; }

        /* --- 🔥 NEW: User Sentiment Stats (Screenshot sarakhe 3 options) --- */
        .stats-grid {
            display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin-bottom: 40px;
        }
        .stat-card {
            background: rgba(15, 23, 42, 0.6); padding: 25px; border-radius: 15px;
            border: 1px solid rgba(255,255,255,0.1); backdrop-filter: blur(10px);
        }
        .stat-card span { display: block; font-size: 11px; font-weight: 800; color: #64748b; text-transform: uppercase; letter-spacing: 1px; margin-bottom: 10px; }
        .stat-card h2 { font-size: 24px; color: var(--accent-blue); font-family: 'Orbitron', sans-serif; }
        .stat-card h2 small { font-size: 14px; color: #64748b; }

        /* --- 🔥 NEW: Feedback Vertical List (Screenshot sarakha ekakhali ek lukan) --- */
        .feedback-list { display: flex; flex-direction: column; gap: 15px; }
        .feedback-entry {
            background: rgba(15, 23, 42, 0.7); padding: 20px 30px; border-radius: 15px;
            border: 1px solid rgba(255,255,255,0.05); display: flex; align-items: center;
            justify-content: space-between; transition: 0.3s;
        }
        .feedback-entry:hover { background: rgba(56, 189, 248, 0.05); border-color: var(--accent-blue); }
        
        .entry-main { display: flex; align-items: center; gap: 20px; }
        .user-icon { width: 45px; height: 45px; background: rgba(56, 189, 248, 0.1); border-radius: 10px; display: flex; align-items: center; justify-content: center; color: var(--accent-blue); font-size: 18px; }
        
        .entry-info h4 { font-size: 15px; color: white; margin-bottom: 4px; }
        .entry-info p { font-size: 13px; color: #94a3b8; font-style: italic; }
        
        .entry-rating { text-align: right; }
        .stars-row { color: var(--accent-yellow); font-size: 12px; margin-bottom: 5px; }
        .ticket-ref { font-size: 11px; color: var(--accent-blue); font-weight: 700; text-transform: uppercase; }

        .no-data { text-align: center; padding: 50px; border: 1px dashed var(--accent-blue); border-radius: 20px; color: #94a3b8; }
    </style>
</head>
<body>

    <aside class="sidebar">
        <h2>SMART_ADMIN</h2>
        <a href="admin_dashboard.jsp" class="nav-link"><i class="fas fa-th-large"></i> Dashboard</a>
        <a href="view_complaints.jsp" class="nav-link"><i class="fas fa-clipboard-list"></i> Complaints</a>
        <a href="view_feedback.jsp" class="nav-link active"><i class="fas fa-star"></i> Feedbacks</a>
        <a href="logout.jsp" class="nav-link" style="margin-top: auto; color: #ef4444;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

    <main class="main-content">
        <div class="header">
            <h1>User Sentiment</h1>
            <p>Monitor quality of resolution and customer satisfaction.</p>
        </div>

        <%
            Connection con = null;
            int totalReviews = 0;
            double avgRating = 0;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
                
                // Stats kadhnya sathi query
                Statement stStats = con.createStatement();
                ResultSet rsStats = stStats.executeQuery("SELECT COUNT(*) as total, AVG(rating) as avg FROM feedback");
                if(rsStats.next()) {
                    totalReviews = rsStats.getInt("total");
                    avgRating = rsStats.getDouble("avg");
                }
        %>

        <div class="stats-grid">
            <div class="stat-card">
                <span>AVERAGE RATING</span>
                <h2><%= String.format("%.1f", avgRating) %> <small>/ 5.0</small></h2>
            </div>
            <div class="stat-card">
                <span>TOTAL REVIEWS</span>
                <h2><%= totalReviews %></h2>
            </div>
            <div class="stat-card">
                <span>SATISFACTION</span>
                <h2><%= (int)(avgRating * 20) %>%</h2>
            </div>
        </div>

        <div class="feedback-list">
            <%
                Statement st = con.createStatement();
                ResultSet rs = st.executeQuery("SELECT * FROM feedback ORDER BY submitted_at DESC");

                int count = totalReviews;
                boolean found = false;
                while(rs.next()) {
                    found = true;
                    int rating = rs.getInt("rating");
            %>
            <div class="feedback-entry">
                <div class="entry-main">
                    <div class="user-icon"><i class="fas fa-user"></i></div>
                    <div class="entry-info">
                        <h4>Feedback Entry #<%= count-- %></h4>
                        <p>"<%= rs.getString("comment") %>"</p>
                        <small style="color: #475569; font-size: 10px;"><%= rs.getString("user_email") %></small>
                    </div>
                </div>
                
                <div class="entry-rating">
                    <div class="stars-row">
                        <% for(int i=1; i<=5; i++) { %>
                            <i class="<%= (i <= rating) ? "fas" : "far" %> fa-star"></i>
                        <% } %>
                    </div>
                    <div class="ticket-ref">Ticket REF: <%= 70 + count %></div>
                </div>
            </div>
            <% 
                }
                if(!found) {
            %>
                <div class="no-data">SYSTEM_MESSAGE: No feedback records found.</div>
            <%
                }
                con.close();
            } catch(Exception e) { out.println("Database Error: " + e.getMessage()); }
            %>
        </div>
    </main>

</body>
</html>