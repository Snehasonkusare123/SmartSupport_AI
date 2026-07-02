<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
    String errorMsg = null;
    if (session.getAttribute("isDeptLoggedIn") != null) {
        response.sendRedirect("dept_dashboard.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<%@ include file="../Front/header.jsp" %>
<head>
    <title>Dept Login | SmartSupport AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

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

        /* --- 🔥 AUTOCOMPLETE BACKGROUND FIX --- */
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
            background: url('<%= request.getContextPath() %>/images/admin2.jpg') no-repeat center center;
            background-size: cover;
            opacity: 0.25; 
            z-index: -3; 
        }

        #particleCanvas {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            z-index: 5;
            pointer-events: none;
        }

        .login-box-wrapper {
            position: relative;
            margin-top: 120px; 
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
            background: conic-gradient(from 0deg, transparent 20%, #fbbf24, #38bdf8, transparent 80%);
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
            background: rgba(15, 23, 42, 0.95); 
            backdrop-filter: blur(25px);
            padding: 50px 40px;
            border-radius: 38px 4px 38px 4px;
            width: 400px;
            text-align: center;
            border: 1px solid rgba(251, 191, 36, 0.1);
        }

        h2 {
            font-family: 'Orbitron', sans-serif;
            letter-spacing: 3px;
            margin-bottom: 35px;
            color: #fbbf24;
            text-transform: uppercase;
            text-shadow: 0 0 15px rgba(251, 191, 36, 0.5);
        }

        .input-group input {
            width: 100%;
            padding: 15px 5px;
            border: none;
            border-bottom: 2px solid rgba(251, 191, 36, 0.2);
            background: transparent;
            color: white;
            font-size: 15px;
            outline: none;
            transition: 0.3s;
        }

        .input-group input:focus {
            border-bottom-color: #fbbf24;
            background: rgba(251, 191, 36, 0.05);
            padding-left: 10px;
        }

        button {
            width: 100%;
            padding: 16px;
            background: linear-gradient(135deg, #fbbf24, #d97706);
            border: none;
            border-radius: 5px 25px 5px 25px;
            font-weight: 800;
            cursor: pointer;
            color: #000;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: 0.4s;
            margin-top: 20px;
        }

        button:hover {
            box-shadow: 0 0 30px rgba(251, 191, 36, 0.6);
            transform: translateY(-2px);
        }

        .reg-link { color: #fbbf24; text-decoration: none; font-size: 13px; font-weight: 700; transition: 0.3s; }
        .reg-link:hover { text-shadow: 0 0 10px #fbbf24; }

        .ultra-overlay{
            position:fixed; top:0; left:0; width:100%; height:100%;
            background:rgba(2,6,23,0.8); backdrop-filter:blur(15px);
            display:flex; justify-content:center; align-items:center; z-index:9999;
        }
        .ultra-box{
            width:350px; padding:40px; border-radius:25px;
            background:#0f172a; text-align:center; border: 1px solid #fbbf24;
            animation: zoomIn 0.3s ease-out;
        }
        @keyframes zoomIn { from { transform: scale(0.8); opacity: 0; } to { transform: scale(1); opacity: 1; } }
        .ultra-icon{ font-size:50px; color:#fbbf24; margin-bottom:15px; }
        .ultra-btn{ margin-top:20px; padding:10px 25px; border-radius:10px; background:#fbbf24; border:none; color:black; font-weight:bold; cursor:pointer; }
    </style>
</head>

<body>

<div class="bg-layer"></div>
<canvas id="particleCanvas"></canvas>

<div class="login-box-wrapper">
    <div class="login-box">
        <h2>Dept Login</h2>

        <%-- ✅ Form मध्ये autocomplete="off" जोडले आहे --%>
        <form method="post" action="${pageContext.request.contextPath}/DeptLoginServlet" autocomplete="off">
            <div class="input-group" style="margin-bottom: 25px;">
                <%-- ✅ Input मध्ये autocomplete="new-email" वापरले आहे --%>
                <input type="email" name="email" placeholder="OFFICIAL_EMAIL" required autocomplete="new-email">
            </div>

            <div class="input-group" style="margin-bottom: 25px;">
                <%-- ✅ Input मध्ये autocomplete="new-password" वापरले आहे --%>
                <input type="password" name="password" placeholder="PASSWORD" required autocomplete="new-password">
            </div>

            <button type="submit">Authorize & Enter</button>
        </form>

        <% if(request.getParameter("error") != null) { %>
        <div id="ultraPopup" class="ultra-overlay">
            <div class="ultra-box">
                <div class="ultra-icon"><i class="fas fa-exclamation-triangle"></i></div>
                <h2 style="color:white; font-size:18px; letter-spacing:1px;">Access Denied</h2>
                <p style="color:#94a3b8; font-size:13px; margin-top:10px;">Invalid credentials. Please verify your department identity.</p>
                <button class="ultra-btn" onclick="closeUltra()">Try Again</button>
            </div>
        </div>
        <% } %>

        <div class="links-container" style="margin-top: 30px;">
            <span style="color: #64748b; font-size: 13px;">New Authority?</span>
            <a href="dept_registration.jsp" class="reg-link"> Register Here</a>
        </div>
    </div>
</div>

<div style="width: 100%; position: relative; z-index: 30;">
    <%@ include file="../Front/footer.jsp" %>
</div>

<script>
    const canvas = document.getElementById('particleCanvas');
    const ctx = canvas.getContext('2d');
    let particles = [];

    function resize() {
        canvas.width = window.innerWidth;
        canvas.height = window.innerHeight;
    }
    window.addEventListener('resize', resize);
    resize();

    class Particle {
        constructor() {
            this.reset();
        }
        reset() {
            this.x = Math.random() * canvas.width;
            this.y = Math.random() * canvas.height;
            this.size = Math.random() * 2 + 1;
            this.speedX = Math.random() * 1 - 0.5;
            this.speedY = Math.random() * 1 - 0.5;
            this.opacity = Math.random() * 0.5 + 0.2;
        }
        update() {
            this.x += this.speedX;
            this.y += this.speedY;
            if (this.x > canvas.width || this.x < 0 || this.y > canvas.height || this.y < 0) this.reset();
        }
        draw() {
            ctx.fillStyle = 'rgba(251, 191, 36, ' + this.opacity + ')';
            ctx.shadowBlur = 8;
            ctx.shadowColor = '#fbbf24';
            ctx.beginPath();
            ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2);
            ctx.fill();
        }
    }

    function init() {
        for (let i = 0; i < 100; i++) particles.push(new Particle());
    }

    function animate() {
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        particles.forEach(p => { p.update(); p.draw(); });
        requestAnimationFrame(animate);
    }

    init();
    animate();

    function closeUltra(){
        document.getElementById("ultraPopup").style.display="none";
    }

    <% if(request.getParameter("logout") != null) { %>
        Swal.fire({
            icon: 'info',
            title: 'Logged Out',
            text: 'You have been successfully logged out.',
            background: '#0f172a',
            color: '#fff',
            confirmButtonColor: '#fbbf24'
        });
    <% } %>
</script>

</body>
</html>