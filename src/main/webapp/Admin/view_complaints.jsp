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
    <title>Admin Control Panel | SmartSupport</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.4/css/lightbox.min.css">
    
    <style>
        :root { --bg-body: #111827; --bg-card: #1f2937; --accent-blue: #38bdf8; --text-gray: #9ca3af; }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        body { background-color: var(--bg-body); color: white; padding-bottom: 50px; }
        
        .top-nav { background: #1e293b; padding: 15px 50px; display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid rgba(56, 189, 248, 0.2); margin-bottom: 30px; }
        .nav-left { display: flex; align-items: center; gap: 10px; font-size: 20px; font-weight: 700; color: var(--accent-blue); }
        .btn-dashboard { background: #7dd3fc; color: #075985; padding: 8px 18px; border-radius: 20px; text-decoration: none; font-weight: 700; font-size: 13px; display: flex; align-items: center; gap: 8px; }
        
        .content-container { padding: 0 50px; }

        .table-header { 
            display: grid; 
            grid-template-columns: 0.5fr 1fr 1.2fr 2fr 1fr 1fr 1.2fr; 
            padding: 10px 25px; 
            color: var(--accent-blue); 
            font-size: 12px; 
            font-weight: 700; 
            text-transform: uppercase;
        }

        .complaint-row { 
            background: rgba(31, 41, 55, 0.5); 
            margin-bottom: 10px; 
            padding: 15px 25px; 
            border-radius: 12px; 
            display: grid; 
            grid-template-columns: 0.5fr 1fr 1.2fr 2fr 1fr 1fr 1.2fr; 
            align-items: center; 
            border: 1px solid rgba(255,255,255,0.03);
        }

        .badge { 
            padding: 5px 12px; border-radius: 20px; font-size: 10px; font-weight: 800; 
            text-transform: uppercase; display: inline-flex; min-width: 100px; justify-content: center;
        }
        .pending { background: rgba(239, 68, 68, 0.1); color: #ef4444; border: 1px solid #ef4444; }
        .in-progress { background: rgba(251, 191, 36, 0.1); color: #fbbf24; border: 1px solid #fbbf24; }
        .solved { background: rgba(34, 197, 94, 0.1); color: #22c55e; border: 1px solid #22c55e; }

        .evidence-img { width: 45px; height: 32px; border-radius: 4px; object-fit: cover; border: 1px solid rgba(56, 189, 248, 0.3); cursor: pointer; }
        .media-group { display: flex; align-items: center; gap: 10px; }
        .audio-icon { color: #38bdf8; font-size: 18px; transition: 0.3s; cursor:pointer; }
        .audio-icon:hover { color: white; }
        .no-media-text { font-size: 10px; color: #4b5563; font-style: italic; }
    </style>
</head>
<body>

<nav class="top-nav">
    <div class="nav-left"><i class="fas fa-shield-alt"></i> Admin Control Panel</div>
    <div style="display: flex; gap: 10px;">
        <a href="complaints_menu.jsp" class="btn-dashboard" style="background: rgba(255,255,255,0.1); color: #fff; border: 1px solid #fff;"><i class="fas fa-arrow-left"></i> Back to Menu</a>
        <a href="admin_dashboard.jsp" class="btn-dashboard"><i class="fas fa-th-large"></i> Dashboard</a>
    </div>
</nav>

<div class="content-container">
<h2 style="margin-bottom: 25px;"><i class="fas fa-list"></i> All User Complaints</h2>

<div class="table-header">
    <div>ID</div><div>User</div><div>Title</div><div>Details</div><div>Evidence</div><div>Status</div><div>Time</div>
</div>

<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");

    String query = "SELECT c.*, u.fullName FROM complaints c JOIN users u ON c.user_email = u.email ORDER BY c.created_at DESC";
    Statement st = con.createStatement();
    ResultSet rs = st.executeQuery(query);

    while(rs.next()) {
        int id = rs.getInt("id");
        String p1 = rs.getString("photo_path1");
        String p2 = rs.getString("photo_path2");
        String p3 = rs.getString("photo_path3");
        String audio = rs.getString("audio_path");
        String status = rs.getString("status");
        boolean hasPhoto = false;

        String statusClass = "pending";
        if(status.equalsIgnoreCase("In-Progress")) statusClass = "in-progress";
        else if(status.equalsIgnoreCase("Solved")) statusClass = "solved";
%>

<div class="complaint-row">
    <div style="color: var(--accent-blue); font-weight: 800;">#<%= id %></div>
    <div style="font-size: 13px;"><%= rs.getString("fullName") %></div>
    <div style="font-weight: 600;"><%= rs.getString("category") %></div>
    <div style="font-size: 11px; color: #cbd5e1;"><%= rs.getString("department") %></div>

    <div class="media-group">
        <% if(p1 != null && !p1.isEmpty() && !p1.equals("default.png")) { hasPhoto = true; %>
            <a href="<%=request.getContextPath()%>/image?name=<%= p1 %>" data-lightbox="admin-ev-<%= id %>">
                <img src="<%=request.getContextPath()%>/image?name=<%= p1 %>" class="evidence-img">
            </a>
            <% if(p2 != null && !p2.isEmpty()) { %>
                <a href="<%=request.getContextPath()%>/image?name=<%= p2 %>" data-lightbox="admin-ev-<%= id %>" style="display:none;"></a>
            <% } %>
            <% if(p3 != null && !p3.isEmpty()) { %>
                <a href="<%=request.getContextPath()%>/image?name=<%= p3 %>" data-lightbox="admin-ev-<%= id %>" style="display:none;"></a>
            <% } %>
        <% } %>

      <% if(!hasPhoto) { %>
    <span class="no-media-text" style="
        display:flex;
        align-items:center;
        gap:6px;
        background: rgba(56,189,248,0.05);
        border:1px dashed rgba(56,189,248,0.3);
        padding:4px 8px;
        border-radius:8px;
        font-size:10px;
        color:#94a3b8;
    ">
        <i class="fas fa-image" style="opacity:0.5;"></i> No Photo
    </span>
<% } %>

        <!-- 🔥 UPDATED AUDIO LOGIC -->
        <% if(audio != null && !audio.equals("none.mp3") && !audio.isEmpty()) { %>
            <a href="<%= request.getContextPath() %>/uploads/<%= audio %>" target="_blank" class="audio-icon">
                <i class="fas fa-volume-up" title="Play Audio"></i>
            </a>
        <% } else { %>
            <i class="fas fa-volume-up audio-icon" onclick="showNoMediaAlert('Audio')" title="No Audio"></i>
        <% } %>
    </div>

    <div>
        <span class="badge <%= statusClass %>"><%= status %></span>
    </div>

    <div style="font-size: 11px; color: #64748b;"><%= rs.getTimestamp("created_at") %></div>
</div>

<% } con.close(); } catch(Exception e) { out.println(e.getMessage()); } %>
</div>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.4/js/lightbox.min.js"></script>

<script>
lightbox.option({ 'resizeDuration': 200, 'wrapAround': true });

function showNoMediaAlert(type) {
    Swal.fire({
        title: 'Not Found',
        text: 'No ' + type.toLowerCase() + ' uploaded.',
        icon: 'info',
        background: '#1f2937',
        color: '#fff',
        confirmButtonColor: '#38bdf8'
    });
}
</script>

</body>
</html>