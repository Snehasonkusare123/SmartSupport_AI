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
    <title>Assign Complaints | Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.4/css/lightbox.min.css">
    
    <style>
        :root { --bg-dark: #020617; --card-bg: #0f172a; --accent-blue: #38bdf8; --text-main: #f1f5f9; --accent-orange: #fbbf24; }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
        body { background-color: var(--bg-dark); color: var(--text-main); display: flex; min-height: 100vh; overflow-x: hidden; position: relative; }

        body::after {
            content: ""; position: fixed; top: -50%; left: -50%; width: 200%; height: 200%;
            background: linear-gradient(45deg, #38bdf8, #22c55e, #fbbf24, #6366f1, #ec4899, #38bdf8);
            background-size: 400% 400%; animation: floatGlow 10s ease infinite alternate;
            z-index: -2; opacity: 0.25; 
        }

        @keyframes floatGlow {
            0% { background-position: 0% 50%; transform: translateY(0px) rotate(0deg); }
            50% { background-position: 100% 50%; transform: translateY(-40px) rotate(2deg); }
            100% { background-position: 0% 50%; transform: translateY(0px) rotate(0deg); }
        }

        .sidebar { width: 280px; background: var(--card-bg); border-right: 1px solid rgba(255,255,255,0.1); padding: 30px 20px; position: fixed; height: 100vh; z-index: 100; }
        .sidebar h2 { font-family: 'Orbitron', sans-serif; color: var(--accent-blue); font-size: 20px; margin-bottom: 40px; text-align: center; }
        .nav-link { color: #94a3b8; text-decoration: none; padding: 15px 20px; border-radius: 12px; margin-bottom: 10px; display: flex; align-items: center; gap: 12px; transition: 0.3s; }
        .nav-link:hover, .nav-link.active { background: rgba(56, 189, 248, 0.1); color: var(--accent-blue); }

        .main-content { flex: 1; margin-left: 280px; padding: 40px; position: relative; z-index: 1; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; border-bottom: 1px solid rgba(255,255,255,0.1); padding-bottom: 15px; }
        .header h1 { font-size: 22px; font-weight: 800; color: var(--accent-blue); font-family: 'Orbitron', sans-serif; }

        .table-container { background: rgba(15, 23, 42, 0.9); border-radius: 20px; padding: 20px; border: 1px solid rgba(255,255,255,0.05); overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; min-width: 900px; }
        th { text-align: left; padding: 15px; color: var(--accent-blue); font-size: 11px; text-transform: uppercase; border-bottom: 2px solid rgba(56, 189, 248, 0.2); }
        td { padding: 15px; border-bottom: 1px solid rgba(255,255,255,0.05); font-size: 13px; color: #fff; vertical-align: middle; }

        .media-group { display: flex; align-items: center; gap: 10px; }
        .evidence-img { width: 50px; height: 35px; border-radius: 4px; object-fit: cover; border: 1px solid rgba(56, 189, 248, 0.3); cursor: pointer; }
        .audio-icon { color: var(--accent-blue); font-size: 18px; cursor: pointer; transition: 0.3s; }
        .audio-icon:hover { color: white; transform: scale(1.1); }
        .no-media-text { font-size: 10px; color: #4b5563; font-style: italic; }

        select { background: #1e293b; color: white; border: 1px solid #38bdf8; border-radius: 5px; padding: 6px; font-size: 12px; outline: none; }
        .btn-assign { background: var(--accent-blue); color: black; border: none; padding: 8px 15px; border-radius: 6px; font-weight: 800; cursor: pointer; font-size: 11px; transition: 0.3s; margin-left: 5px; }
        .btn-assign:hover { background: #fff; transform: scale(1.05); }
    </style>
</head>
<body>

    <aside class="sidebar">
        <h2>SMART_ADMIN</h2>
        <a href="admin_dashboard.jsp" class="nav-link"><i class="fas fa-th-large"></i> Dashboard</a>
        <a href="complaints_menu.jsp" class="nav-link active"><i class="fas fa-clipboard-list"></i> Complaints Center</a>
        <a href="view_feedback.jsp" class="nav-link"><i class="fas fa-star"></i> Feedbacks</a>
        <a href="logout.jsp" class="nav-link" style="margin-top: auto; color: #ef4444;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

    <main class="main-content">
        <div class="header">
            <h1>ASSIGN_PENDING_CASES</h1>
            <a href="complaints_menu.jsp" style="text-decoration: none; color: var(--accent-blue); font-size: 13px; font-weight: bold;">
                <i class="fas fa-arrow-left"></i> Back to Menu
            </a>
        </div>
        
        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th>ID</th><th>Category</th><th>Details</th><th>Evidence</th><th>User Email</th><th>Assign To Dept</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
                            
                            PreparedStatement ps = con.prepareStatement("SELECT * FROM complaints WHERE status='Pending' ORDER BY created_at DESC");
                            ResultSet rs = ps.executeQuery();
                            
                            while(rs.next()){
                                int id = rs.getInt("id");
                                String p1 = rs.getString("photo_path1");
                                String p2 = rs.getString("photo_path2");
                                String p3 = rs.getString("photo_path3");
                                String audio = rs.getString("audio_path");
                                boolean hasPhoto = false;
                    %>
                    <tr>
                        <td style="color: var(--accent-blue); font-weight: bold;">#<%= id %></td>
                        <td style="font-weight: 600;"><%= rs.getString("category") %></td>
                        <td style="font-size: 11px; color: #94a3b8;"><%= rs.getString("department") %></td>
                        <td>
                            <div class="media-group">
                                <% if(p1 != null && !p1.isEmpty() && !p1.equals("default.png")) { hasPhoto = true; %>
                                    <a href="<%=request.getContextPath()%>/image?name=<%= p1 %>" data-lightbox="assign-<%= id %>">
                                        <img src="<%=request.getContextPath()%>/image?name=<%= p1 %>" class="evidence-img">
                                    </a>
                                    <% if(p2 != null && !p2.isEmpty()) { %> <a href="<%=request.getContextPath()%>/image?name=<%= p2 %>" data-lightbox="assign-<%= id %>" style="display:none;"></a> <% } %>
                                    <% if(p3 != null && !p3.isEmpty()) { %> <a href="<%=request.getContextPath()%>/image?name=<%= p3 %>" data-lightbox="assign-<%= id %>" style="display:none;"></a> <% } %>
                                <% } %>

                                <% if(!hasPhoto) { %>
                                    <span class="no-media-text">No Photo</span>
                                <% } %>

                                <% if(audio != null && !audio.equals("none.mp3") && !audio.isEmpty()) { %>
                                    <a href="<%= request.getContextPath() %>/uploads/<%= audio %>" target="_blank" class="audio-icon">
                                        <i class="fas fa-volume-up" title="Listen Audio"></i>
                                    </a>
                                <% } else { %>
                                    <i class="fas fa-volume-up audio-icon" style="opacity: 0.2;" onclick="showNoMediaAlert('Audio')"></i>
                                <% } %>
                            </div>
                        </td>
                        <td style="font-size: 11px; color: #94a3b8;"><%= rs.getString("user_email") %></td>
                        <td>
                            <form action="<%= request.getContextPath() %>/AssignComplaintServlet" method="post" style="display: flex; align-items: center;">
                                <input type="hidden" name="complaint_id" value="<%= id %>">
                                <select name="department" required>
                                    <option value="" disabled selected>-- Choose Department --</option>
                                    <option value="Municipal">Mahanagarpalika (Municipal)</option>
                                    <option value="Electricity">MSEB (Electricity)</option>
                                    <option value="Water">Water Supply Dept</option>
                                    <option value="Education">Education Department</option>
                                    <option value="Police">Cyber / Local Police</option>
                                    <option value="Health">Public Health / Hospital</option>
                                    <option value="Transport">ST / Public Transport</option>
                                    <option value="Agriculture">Agriculture / Farming</option>
                                    <option value="Environment">Forest & Environment</option>
                                </select>
                                <button type="submit" class="btn-assign">Assign</button>
                            </form>
                        </td>
                    </tr>
                    <% } con.close(); } catch(Exception e) { out.println("System Error: " + e.getMessage()); } %>
                </tbody>
            </table>
        </div>
    </main>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.4/js/lightbox.min.js"></script>
    <script>
        lightbox.option({ 'resizeDuration': 200, 'wrapAround': true, 'albumLabel': "Evidence %1 of %2" });

        const urlParams = new URLSearchParams(window.location.search);
        if (urlParams.get('assign') === 'success') {
            Swal.fire({
                title: 'Case Assigned!',
                text: 'Moved to In-Progress. Track it in All Complaints.',
                icon: 'success',
                background: '#0f172a',
                color: '#ffffff',
                confirmButtonColor: '#38bdf8'
            });
        }

        function showNoMediaAlert(type) {
            Swal.fire({
                title: 'Not Found',
                text: 'No ' + type.toLowerCase() + ' evidence uploaded by user.',
                icon: 'info',
                background: '#0f172a',
                color: '#ffffff',
                confirmButtonColor: '#38bdf8'
            });
        }
    </script>
</body>
</html>