<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String id = request.getParameter("id");
    String subject = "Notification";
    String message = "No message content found.";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
        String sql = "SELECT * FROM notifications WHERE id=?";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setString(1, id);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            subject = rs.getString("subject");
            message = rs.getString("message");
        }
        con.close();
    } catch(Exception e){
        out.println("<p style='color:white;'>Error: " + e.getMessage() + "</p>");
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= subject %> | SmartSupport AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@700&family=Plus+Jakarta+Sans:wght@300;400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            background: #020617;
            color: #f8fafc;
            font-family: 'Plus Jakarta Sans', sans-serif;
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            position: relative;
        }

        /* ✨ Moving Dots Background */
        body::after {
            content: "";
            position: fixed;
            top: 0; left: 0;
            width: 200%; height: 200%;
            background-image: radial-gradient(circle, rgba(56, 189, 248, 0.1) 2px, transparent 2px);
            background-size: 60px 60px;
            animation: moveBg 100s linear infinite;
            z-index: -1;
        }

        @keyframes moveBg {
            from { transform: translate(0, 0); }
            to { transform: translate(-50%, -50%); }
        }

        /* 🔥 Animated Border Container */
        .border-box {
            position: relative;
            width: 700px;
            max-width: 90%;
            background: rgba(15, 23, 42, 0.9);
            border-radius: 24px;
            padding: 3px; 
            overflow: hidden;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5);
        }

        /* ती फिरणारी Gradient ओळ */
        .border-box::before {
            content: "";
            position: absolute;
            width: 150%;
            height: 150%;
            background: conic-gradient(from 0deg, transparent 20%, #22c55e, #3b82f6, transparent 80%);
            top: -25%;
            left: -25%;
            animation: rotateBorder 4s linear infinite;
            z-index: 0;
        }

        @keyframes rotateBorder {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }

       
        .inner-content {
            position: relative;
            background: #0f172a;
            border-radius: 22px;
            padding: 40px;
            z-index: 1;
        }

        .back-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: rgba(56, 189, 248, 0.1);
            color: #38bdf8;
            border: 1px solid rgba(56, 189, 248, 0.3);
            padding: 10px 18px;
            border-radius: 12px;
            text-decoration: none;
            font-weight: 600;
            font-size: 14px;
            transition: 0.3s;
            margin-bottom: 25px;
            cursor: pointer;
        }

        .back-btn:hover { background: #38bdf8; color: #020617; transform: translateX(-5px); }

        h2 {
            font-family: 'Orbitron', sans-serif;
            color: #38bdf8;
            font-size: 22px;
            margin-bottom: 20px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .message-content {
            background: rgba(2, 6, 23, 0.6);
            border: 1px solid rgba(255, 255, 255, 0.05);
            padding: 25px;
            border-radius: 16px;
            color: #cbd5e1;
            line-height: 1.8;
            font-size: 15px;
            white-space: pre-wrap;
            max-height: 350px;
            overflow-y: auto;
        }

        .message-content::-webkit-scrollbar { width: 5px; }
        .message-content::-webkit-scrollbar-thumb { background: #38bdf8; border-radius: 10px; }

        .footer-note {
            margin-top: 25px;
            font-size: 11px;
            color: #64748b;
            text-align: center;
            padding-top: 15px;
            border-top: 1px solid rgba(255, 255, 255, 0.05);
        }
    </style>
</head>
<body>

    <div class="border-box">
        <div class="inner-content">
            <a href="user_home.jsp" class="back-btn">
                <i class="fas fa-arrow-left"></i> Back
            </a>

            <h2><%= subject %></h2>

            <div class="message-content">
                <%= message %>
            </div>

            <div class="footer-note">
                <i class="fas fa-magic"></i> AI Powered Notification System
            </div>
        </div>
    </div>

    <script>
        document.body.onclick = function(e) {
            if (e.target === document.body) { window.location = "user_home.jsp"; }
        };
    </script>

</body>
</html>