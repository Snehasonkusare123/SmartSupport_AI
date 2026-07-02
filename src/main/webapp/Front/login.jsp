<%@ page import="java.sql.*, javax.sql.*, javax.naming.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    String errorMsg = null;

    if("POST".equalsIgnoreCase(request.getMethod())) {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if(email != null && password != null && !email.isEmpty() && !password.isEmpty()) {
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;

            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
                ps = con.prepareStatement("SELECT * FROM users WHERE email=? AND password=?");
                ps.setString(1, email);
                ps.setString(2, password);
                rs = ps.executeQuery();

                if(rs.next()) {
                    session.setAttribute("userEmail", email);
                    session.setAttribute("userName", rs.getString("fullName"));
                    response.sendRedirect(request.getContextPath() + "/User/user_home.jsp");
                    return;
                } else {
                    errorMsg = "Invalid Email or Password!";
                }
            } catch(Exception e) {
                errorMsg = "Error: " + e.getMessage();
            } finally {
                if(rs != null) try { rs.close(); } catch(Exception e) {}
                if(ps != null) try { ps.close(); } catch(Exception e) {}
                if(con != null) try { con.close(); } catch(Exception e) {}
            }
        } else {
            errorMsg = "Please enter Email and Password!";
        }
    }
%>

<!DOCTYPE html>
<html>
<%@ include file="header.jsp" %>
<head>
    <title>Login | SmartSupport</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }

        body {
            background: #020617; 
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            align-items: center;
            overflow-x: hidden;
            position: relative;
        }

        /* --- 🔥 AUTOFILL BACKGROUND FIX --- */
        input:-webkit-autofill,
        input:-webkit-autofill:hover, 
        input:-webkit-autofill:focus, 
        input:-webkit-autofill:active{
            -webkit-box-shadow: 0 0 0 30px #0f172a inset !important;
            -webkit-text-fill-color: white !important;
            transition: background-color 5000s ease-in-out 0s;
        }

        .bg-layer {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: url('<%= request.getContextPath() %>/images/ulogin.jpg') no-repeat center center;
            background-size: cover;
            opacity: 0.35; 
            z-index: -3; 
            animation: bgMove 30s linear infinite alternate;
        }

        @keyframes bgMove {
            from { transform: scale(1) translate(0, 0); }
            to { transform: scale(1.1) translate(-20px, -20px); }
        }

        #particleCanvas {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            z-index: 5;
            pointer-events: none;
        }

        .login-box-wrapper {
            position: relative;
            margin-top: 100px;
            margin-bottom: 50px;
            padding: 3px;
            overflow: hidden;
            border-radius: 40px 5px 40px 5px;
            z-index: 10;
        }

        .login-box-wrapper::before {
            content: "";
            position: absolute;
            width: 200%;
            height: 200%;
            background: conic-gradient(from 0deg, transparent 20%, #22c55e, #3b82f6, transparent 80%);
            top: -50%;
            left: -50%;
            animation: rotateLine 3s linear infinite;
            z-index: -1;
        }

        @keyframes rotateLine {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }

        .login-box {
            background: rgba(15, 23, 42, 0.9); 
            backdrop-filter: blur(25px);
            padding: 50px 40px;
            border-radius: 38px 4px 38px 4px;
            width: 400px;
            text-align: center;
        }

        h2 {
            font-family: 'Orbitron', sans-serif;
            letter-spacing: 4px;
            margin-bottom: 35px;
            color: #fff;
            text-transform: uppercase;
            text-shadow: 0 0 20px rgba(255, 77, 77, 0.8);
        }

        input {
            width: 100%;
            padding: 15px 5px;
            border: none;
            border-bottom: 2px solid rgba(255, 255, 255, 0.2);
            background: transparent;
            color: white;
            font-size: 16px;
            outline: none;
        }

        input:focus {
            border-bottom-color: #ff4d4d;
            padding-left: 10px;
            background: rgba(255, 77, 77, 0.05);
        }

        button {
            width: 100%;
            padding: 16px;
            background: linear-gradient(135deg, #ff4d4d, #b91c1c);
            border: none;
            border-radius: 5px 25px 5px 25px;
            font-weight: 800;
            cursor: pointer;
            color: white;
            text-transform: uppercase;
            letter-spacing: 2px;
            transition: 0.4s;
            box-shadow: 0 5px 15px rgba(255, 77, 77, 0.4);
        }

        button:hover {
            box-shadow: 0 0 40px #ff4d4d;
            transform: translateY(-3px);
        }

        a { color: #ff4d4d; text-decoration: none; font-size: 13px; font-weight: 700; }
        
        .ultra-overlay{
            position:fixed; top:0; left:0; width:100%; height:100%;
            background:rgba(2,6,23,0.7); backdrop-filter:blur(20px);
            display:flex; justify-content:center; align-items:center; z-index:9999;
        }
        .ultra-box{
            position:relative; width:400px; padding:40px; border-radius:30px;
            background:#020617; text-align:center; border: 1px solid #ff4d4d;
        }
        .ultra-icon{ font-size:50px; color:#ff4d4d; margin-bottom:15px; }
        .ultra-btn{ margin-top:20px; padding:12px 30px; border-radius:20px; background:#ff4d4d; border:none; color:white; cursor:pointer; }
    </style>
</head>

<body onload="document.getElementById('loginForm').reset();">

<div class="bg-layer"></div>
<canvas id="particleCanvas"></canvas>

<div class="login-box-wrapper">
    <div class="login-box">
        <h2>User Login</h2>

        <%-- ✅ Form ला ID दिला आहे जेणेकरून तो onload वर reset होईल --%>
        <form id="loginForm" method="post" action="login.jsp" autocomplete="on">
            <div class="input-group" style="margin-bottom: 25px;">
                <%-- ✅ Email Suggestions येण्यासाठी autocomplete="username" --%>
                <input type="email" name="email" placeholder="USER_EMAIL" required autocomplete="username">
            </div>

            <div class="input-group" style="margin-bottom: 25px;">
                <%-- ✅ इमेलचे सजेशन टाळण्यासाठी autocomplete="new-password" --%>
                <input type="password" name="password" placeholder="PASSWORD" required autocomplete="new-password">
            </div>

            <button type="submit">Verify & Proceed</button>
        </form>

        <% if(errorMsg != null) { %>
        <div id="ultraPopup" class="ultra-overlay">
            <div class="ultra-box">
                <div class="ultra-icon">🚫</div>
                <h2>Authentication Failed</h2>
                <p style="color:white;"><%= errorMsg %></p>
                <button class="ultra-btn" onclick="closeUltra()">Retry</button>
            </div>
        </div>
        <% } %>

        <div class="links-container" style="margin-top: 30px;">
            <a href="<%= request.getContextPath() %>/User/forget_password.jsp" style="display: block; margin-bottom: 12px;">
                Forgot Password?
            </a>
            <a href="registration.jsp" style="opacity: 0.8;">
                Request New Access
            </a>
        </div>
    </div>
</div>

<div style="width: 100%; position: relative; z-index: 30;">
    <%@ include file="footer.jsp" %>
</div>

<script>
    const canvas = document.getElementById('particleCanvas');
    const ctx = canvas.getContext('2d');
    let particles = [];

    function resize() { canvas.width = window.innerWidth; canvas.height = window.innerHeight; }
    window.addEventListener('resize', resize);
    resize();

    class Particle {
        constructor() {
            this.x = Math.random() * canvas.width;
            this.y = Math.random() * canvas.height;
            this.size = Math.random() * 2 + 1;
            this.speedX = Math.random() * 1.5 - 0.75;
            this.speedY = Math.random() * 1.5 - 0.75;
            this.opacity = Math.random() * 0.5 + 0.3;
        }
        update() {
            this.x += this.speedX; this.y += this.speedY;
            if (this.x > canvas.width) this.x = 0;
            if (this.x < 0) this.x = canvas.width;
            if (this.y > canvas.height) this.y = 0;
            if (this.y < 0) this.y = canvas.height;
        }
        draw() {
        	ctx.fillStyle = 'rgba(255, 77, 77, ' + this.opacity + ')';
            ctx.shadowBlur = 5; ctx.shadowColor = '#ff4d4d';
            ctx.beginPath(); ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2); ctx.fill();
        }
    }

    function init() {
        particles = [];
        for (let i = 0; i < 150; i++) particles.push(new Particle());
    }

    function animate() {
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        particles.forEach(p => { p.update(); p.draw(); });
        requestAnimationFrame(animate);
    }

    init();
    animate();

    function closeUltra(){ document.getElementById("ultraPopup").style.display="none"; }
</script>

</body>
</html>