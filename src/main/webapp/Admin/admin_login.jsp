<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="/Front/header.jsp" %> 

<%
    String errorMsg = null;
    String adminUser = request.getParameter("adminID");
    String adminPass = request.getParameter("adminPass");

    if(adminUser != null && adminPass != null) {
        Connection con = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            String sql = "SELECT * FROM admin WHERE username=? AND password=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, adminUser);
            ps.setString(2, adminPass);
            
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                session.setAttribute("isAdminLoggedIn", "true");
                session.setAttribute("adminName", rs.getString("admin_name"));
                response.sendRedirect("admin_dashboard.jsp");
                return;
            } else {
                errorMsg = "Access Denied: Invalid Admin Credentials!";
            }
        } catch(Exception e) {
            errorMsg = "Database Error: " + e.getMessage();
        } finally {
            if(con != null) try { con.close(); } catch(Exception e) {}
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Access | SmartSupport</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@700&family=Plus+Jakarta+Sans:wght@400;800&display=swap" rel="stylesheet">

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

        .bg-layer {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: url('<%= request.getContextPath() %>/images/adminlogin.jpg') no-repeat center center;
            background-size: cover;
            opacity: 0.45; 
            z-index: -3; 
            animation: bgZoom 20s infinite alternate;
        }

        @keyframes bgZoom {
            from { transform: scale(1); }
            to { transform: scale(1.1); }
        }

        #particleCanvas {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            z-index: -1;
            pointer-events: none;
        }

        .admin-card {
            background: rgba(15, 23, 42, 0.75);
            backdrop-filter: blur(20px);
            padding: 50px 40px;
            border-radius: 5px 40px 5px 40px;
            width: 400px;
            text-align: center;
            border: 2px solid #ff6b6b;
            box-shadow: 0 0 50px rgba(255, 107, 107, 0.2);
            margin-top: 120px;
            margin-bottom: 60px;
            position: relative;
            z-index: 10;
        }

        h2 {
            font-family: 'Orbitron', sans-serif;
            color: #ff6b6b;
            font-size: 22px;
            margin-bottom: 35px;
            letter-spacing: 2px;
            text-transform: uppercase;
            text-shadow: 0 0 15px rgba(255, 107, 107, 0.5);
        }

        .input-group { margin-bottom: 25px; position: relative; }

        input {
            width: 100%;
            padding: 15px;
            background: transparent;
            border: none;
            border-bottom: 2px solid rgba(255, 107, 107, 0.2);
            color: white;
            font-size: 16px;
            outline: none;
            transition: 0.4s;
        }

        input:focus { border-bottom-color: #ff6b6b; background: rgba(255, 107, 107, 0.05); }

        .btn-admin {
            width: 100%;
            padding: 16px;
            background: linear-gradient(90deg, #ff6b6b, #ee5253);
            color: white;
            border: none;
            border-radius: 5px 20px 5px 20px;
            font-weight: 800;
            cursor: pointer;
            text-transform: uppercase;
            letter-spacing: 2px;
            transition: 0.4s;
        }

        .btn-admin:hover {
            box-shadow: 0 0 30px #ff6b6b;
            transform: scale(1.02);
        }

        .error { color: #ff6b6b; font-size: 14px; margin-top: 15px; font-weight: 700; }
      
        /* 💀 GLITCH ERROR POPUP */
.glitch-error{
    position:fixed;
    top:50%;
    left:50%;
    transform:translate(-50%,-50%);
    width:400px;
    padding:30px;
    background:rgba(0,0,0,0.9);
    border:2px solid #ff0000;
    text-align:center;
    z-index:9999;
    box-shadow:0 0 40px red;
    animation:fadeIn 0.3s ease;
}

.glitch-error h2{
    color:#ff0000;
    font-family:'Orbitron';
    letter-spacing:3px;
    animation:glitch 0.5s infinite;
}

.glitch-error p{
    color:white;
    margin-top:10px;
}

@keyframes glitch{
    0%{text-shadow:2px 2px red;}
    25%{text-shadow:-2px -2px blue;}
    50%{text-shadow:2px -2px red;}
    75%{text-shadow:-2px 2px blue;}
    100%{text-shadow:2px 2px red;}
}

@keyframes fadeIn{
    from{opacity:0;transform:translate(-50%,-60%);}
    to{opacity:1;transform:translate(-50%,-50%);}
}
    </style>
</head>
<body>

    <div class="bg-layer"></div>
    <canvas id="particleCanvas"></canvas>

    <div class="admin-card">
        <h2>Admin Portal</h2>

        <form method="post" action="admin_login.jsp" autocomplete="off">
    
    
    <input type="text" name="fakeusernameremembered" style="display:none">
    <input type="password" name="fakepasswordremembered" style="display:none">

    <div class="input-group">
        <input type="text" name="adminID" placeholder="ADMIN_IDENTIFIER" 
               autocomplete="new-password" required>
    </div>

    <div class="input-group">
        <input type="password" name="adminPass" placeholder="SECURITY_KEY" 
               autocomplete="new-password" required>
    </div>

    <button type="submit" class="btn-admin">Authorize Admin ✓</button>
 	</form>

        <% if(errorMsg != null) { %>
			<div id="errorPopup" class="glitch-error">
    		<h2>⚠ ACCESS DENIED ⚠</h2>
    		<p><%= errorMsg %></p>
			</div>
		<% } %>
    </div>

    <script>
        const canvas = document.getElementById('particleCanvas');
        const ctx = canvas.getContext('2d');
        function resize() { canvas.width = window.innerWidth; canvas.height = window.innerHeight; }
        window.addEventListener('resize', resize);
        resize();
        let particles = [];
        class Particle {
            constructor() {
                this.x = Math.random() * canvas.width;
                this.y = Math.random() * canvas.height;
                this.size = Math.random() * 2 + 1;
                this.speedX = Math.random() * 1 - 0.5;
                this.speedY = Math.random() * 1 - 0.5;
            }
            update() {
                this.x += this.speedX; this.y += this.speedY;
                if (this.x > canvas.width) this.x = 0; if (this.x < 0) this.x = canvas.width;
                if (this.y > canvas.height) this.y = 0; if (this.y < 0) this.y = canvas.height;
            }
            draw() {
                ctx.fillStyle = 'rgba(255, 107, 107, 0.5)';
                ctx.beginPath(); ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2); ctx.fill();
            }
        }
        function init() { for (let i = 0; i < 150; i++) { particles.push(new Particle()); } }
        function animate() { ctx.clearRect(0, 0, canvas.width, canvas.height); particles.forEach(p => { p.update(); p.draw(); }); requestAnimationFrame(animate); }
        init(); animate();
        
        window.onload = function(){

            let err = document.getElementById("errorPopup");

            if(err){
                setTimeout(()=>{
                    err.style.display="none";
                },1000);

                if(window.history.replaceState){
                    window.history.replaceState(null, null, window.location.pathname);
                }
            }
        };
    </script>

    <div style="width: 100%;">
        <%@ include file="/Front/footer.jsp" %>
    </div>

</body>
</html>