<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%@ include file="user_header.jsp" %>

<%
    String userName = (String) session.getAttribute("userName"); 
    String userEmail = (String) session.getAttribute("userEmail");

    if (userEmail == null) {
        response.sendRedirect(request.getContextPath() + "/Front/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>User Dashboard | SmartSupport</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@700&family=Plus+Jakarta+Sans:wght@300;600;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
        body { 
            background: #020617; 
            color: white; 
            min-height: 100vh; 
            display: flex; 
            flex-direction: column; 
            overflow-x: hidden;
            position: relative;
        }

        body::before {
            content: "";
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            background: url('<%= request.getContextPath() %>/images/user_backgra.jpg') no-repeat center center;
            background-size: cover;
            opacity: 0.4;
            z-index: -2;
            filter: contrast(110%) brightness(60%);
        }

        body::after {
            content: "";
            position: fixed;
            top: 0; left: 0;
            width: 200%; height: 200%;
            background-image: radial-gradient(circle, rgba(56, 189, 248, 0.2) 2px, transparent 2px);
            background-size: 70px 70px;
            animation: moveBg 80s linear infinite;
            z-index: -1;
            pointer-events: none;
        }

        @keyframes moveBg {
            from { transform: translate(0, 0); }
            to { transform: translate(-50%, -50%); }
        }

        nav .nav-links { display: none !important; }

        .dashboard-content { flex: 1; padding: 60px 10%; position: relative; z-index: 10; }
        
        .welcome-banner {
            background: rgba(56, 189, 248, 0.05);
            border-left: 5px solid #38bdf8;
            padding: 30px;
            border-radius: 0 20px 20px 0;
            margin-bottom: 50px;
            backdrop-filter: blur(5px);
            animation: slideInBanner 1s ease-out;
        }

        @keyframes slideInBanner { 
            from { opacity: 0; transform: translateX(-50px); } 
            to { opacity: 1; transform: translateX(0); } 
        }

        .welcome-banner h1 { font-family: 'Orbitron', sans-serif; font-size: 32px; letter-spacing: 2px; }
        .welcome-banner h1 span { color: #38bdf8; text-shadow: 0 0 15px rgba(56, 189, 248, 0.5); }
        .welcome-banner p { color: #94a3b8; margin-top: 10px; font-weight: 600; font-size: 14px; }

        .module-grid { 
            display: grid; 
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); 
            gap: 25px; 
            animation: fadeInUp 1.2s ease-out 0.5s both;
        }

        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(40px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .module-card {
            background: rgba(15, 23, 42, 0.7);
            border: 1px solid rgba(56, 189, 248, 0.2);
            padding: 35px 25px;
            border-radius: 25px;
            text-align: center;
            text-decoration: none;
            color: white;
            transition: 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            backdrop-filter: blur(15px);
        }

        .module-card:hover {
            transform: translateY(-12px) scale(1.02);
            border-color: #38bdf8;
            box-shadow: 0 15px 35px rgba(56, 189, 248, 0.15);
            background: rgba(15, 23, 42, 0.8);
        }

        .module-card i { font-size: 45px; color: #38bdf8; margin-bottom: 20px; display: block; }
        .module-card h3 { font-family: 'Orbitron', sans-serif; font-size: 18px; margin-bottom: 12px; text-transform: uppercase; letter-spacing: 1px; }
        .module-card p { color: #94a3b8; font-size: 13px; line-height: 1.5; }

        .notif-item:hover { background: rgba(56, 189, 248, 0.1); }
        #notifPanel::-webkit-scrollbar { width: 5px; }
        #notifPanel::-webkit-scrollbar-thumb { background: #38bdf8; border-radius: 10px; }
    </style>
</head>
<body>

    <div id="notifBtn" style="position: fixed; top: 90px; right: 280px; cursor: pointer; z-index: 10000; display: flex; align-items: center;">
        <i class="fas fa-bell" style="font-size: 24px; color: #38bdf8; text-shadow: 0 0 10px rgba(56,189,248,0.5);"></i>
        <span id="notifBadge" style="background: red; color: white; border-radius: 50%; padding: 2px 6px; font-size: 10px; margin-left: -10px; margin-top: -15px;">!</span>
    </div>

    <div id="notifPanel" style="position: fixed; top: 135px; right: 20px; width: 350px; background: rgba(15, 23, 42, 0.98); border: 1px solid #38bdf8; border-radius: 15px; display: none; z-index: 9999; max-height: 450px; overflow-y: auto; backdrop-filter: blur(20px); box-shadow: 0 15px 40px rgba(0,0,0,0.8);">
        <div style="padding: 15px; border-bottom: 1px solid rgba(56,189,248,0.2); display: flex; justify-content: space-between; align-items: center;">
            <h4 style="color: #38bdf8; font-family: 'Orbitron'; font-size: 13px; letter-spacing: 1px;">SYSTEM NOTIFICATIONS</h4>
            <i class="fas fa-times" id="closeNotif" style="cursor: pointer; color: #94a3b8;"></i>
        </div>
        <div id="notifList">
            <%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
        String sql = "SELECT * FROM notifications WHERE user_email = ? ORDER BY created_at DESC LIMIT 10";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setString(1, userEmail);
        ResultSet rs = ps.executeQuery();
        boolean hasNotif = false;
        
        while(rs.next()) {
            hasNotif = true;
            String testMsg = rs.getString("message");
            
%>
            <div class="notif-item" 
     						onclick="window.location='view_notification.jsp?id=<%= rs.getInt("id") %>'">
               <textarea class="hidden-msg" style="display:none;"><%= rs.getString("message") %></textarea>
				<input type="hidden" class="hidden-sub" value="<%= rs.getString("subject") %>">
                
                <p style="font-size: 13px; font-weight: bold; color: #38bdf8;"><%= rs.getString("subject") %></p>
                <p style="font-size: 10px; color: #64748b;"><i class="far fa-clock"></i> <%= rs.getTimestamp("created_at") %></p>
            </div>
<% 
        } // while loop बंद
        
        if(!hasNotif) {
            out.println("<p style='padding:20px; text-align:center; color:#64748b; font-size:12px;'>No notifications yet.</p>");
        }
        con.close();
    } catch(Exception e) { 
        e.printStackTrace(); 
    } 
%>
        </div> </div> <div id="mailNotification" style="position: fixed; top: 90px; right: 20px; background: linear-gradient(135deg, #0f172a, #1e293b); border: 1px solid rgba(56,189,248,0.4); color: white; padding: 12px 18px; border-radius: 10px; box-shadow: 0 8px 20px rgba(0,0,0,0.5); z-index: 9998; min-width: 240px; font-size: 13px; display: none;">
        <i class="fas fa-envelope" style="color:#38bdf8;"></i> Mail sent to <b><%= userEmail %></b>
    </div>

    <div class="dashboard-content">
        <div class="welcome-banner">
            <h1>Welcome Back, <span><%= (userName != null) ? userName : "Authorized User" %>!</span></h1>
            <p>> Multi-Domain Complaint Management System v1.0 </p>
        </div>
        <div class="module-grid">
            <a href="submit_complaint.jsp" class="module-card">
                <i class="fas fa-edit"></i> <h3>Log Complaint</h3>
                <p>Register complaints across various domains with text, audio, and images</p>
            </a>
            <a href="track_status.jsp" class="module-card">
                <i class="fas fa-search-location"></i> <h3>Live Tracking</h3>
                <p>Monitor your active complaints and view resolution history in real-time</p>
            </a>
            <a href="ai_assistant.jsp" class="module-card">
                <i class="fas fa-robot"></i> <h3>AI Assistant</h3>
                <p>Get instant answers via our NLP-based intelligent chatbot</p>
            </a>
            <a href="feedback.jsp" class="module-card">
                <i class="fas fa-comment-dots"></i> <h3>Feedback</h3>
                <p>Provide your valuable feedback to help us improve the system</p>
            </a>
        </div>
    </div>

    <script>
        // Notification Panel Logic
        const notifBtn = document.getElementById("notifBtn");
        const notifPanel = document.getElementById("notifPanel");
        const closeNotif = document.getElementById("closeNotif");
        const notifBadge = document.getElementById("notifBadge");

        notifBtn.onclick = () => {
            notifPanel.style.display = notifPanel.style.display === "none" ? "block" : "none";
            notifBadge.style.display = "none";
        };
        closeNotif.onclick = () => notifPanel.style.display = "none";

        // 🔥 SweetAlert for reading message
        function readFullMsg(element) {

    const subject = element.querySelector(".hidden-sub").value;
    const message = element.querySelector(".hidden-msg").innerText;

    console.log("Subject:", subject);
    console.log("Message:", message);

    if(!message || message.trim() === "") {
        Swal.fire("Error", "No data found!", "error");
        return;
    }

    Swal.fire({
        title: `<span style="color:#38bdf8;">${subject}</span>`,
        html: `<div style="
            text-align:left;
            white-space:pre-wrap;
            padding:15px;
            background:#0f172a;
            border:1px solid #38bdf8;
            border-radius:10px;
        ">${message}</div>`,
        background: '#020617',
        confirmButtonColor: '#38bdf8'
    });
}
    </script>

    <div style="width: 100%;">
        <%@ include file="../Front/footer.jsp" %>
    </div>
</body>
</html>