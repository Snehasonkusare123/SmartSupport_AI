<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if(session.getAttribute("resetEmail") == null) {
        response.sendRedirect("forget_password.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Reset Key | SmartSupport</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
        body {
            background: #020617;
            height: 100vh;
            display: flex; justify-content: center; align-items: center;
            overflow: hidden;
            position: relative;
        }

        /* DYNAMIC CYBER GRID BACKGROUND */
        .grid-bg {
            position: absolute;
            width: 200%; height: 200%;
            background-image: linear-gradient(rgba(56, 189, 248, 0.05) 1px, transparent 1px), 
                              linear-gradient(90deg, rgba(56, 189, 248, 0.05) 1px, transparent 1px);
            background-size: 50px 50px;
            transform: perspective(500px) rotateX(60deg);
            animation: moveGrid 10s linear infinite;
            z-index: -1;
        }

        @keyframes moveGrid {
            from { transform: perspective(500px) rotateX(60deg) translateY(0); }
            to { transform: perspective(500px) rotateX(60deg) translateY(50px); }
        }

        .reset-card {
            background: rgba(15, 23, 42, 0.8);
            backdrop-filter: blur(20px);
            padding: 50px 40px;
            border-radius: 40px 5px 40px 5px;
            width: 400px;
            text-align: center;
            border: 2px solid #38bdf8;
            box-shadow: 0 0 50px rgba(56, 189, 248, 0.2);
            animation: cardIn 0.6s ease-out;
        }

        @keyframes cardIn { from { opacity: 0; transform: scale(0.9); } to { opacity: 1; transform: scale(1); } }

        h2 { font-family: 'Orbitron', sans-serif; color: #38bdf8; letter-spacing: 2px; margin-bottom: 20px; }
        
        .input-box { position: relative; margin-bottom: 25px; }
        
        input {
            width: 100%; padding: 15px; background: transparent;
            border: none; border-bottom: 2px solid rgba(255, 255, 255, 0.1);
            color: white; outline: none; transition: 0.3s;
        }
        
        input:focus { border-bottom-color: #38bdf8; }

        /* SHOW PASSWORD ICON */
        .toggle-pass {
            position: absolute;
            right: 15px; top: 18px;
            color: rgba(255, 255, 255, 0.4);
            cursor: pointer;
            transition: 0.3s;
        }
        .toggle-pass:hover { color: #38bdf8; }

        .update-btn {
            width: 100%; padding: 16px;
            background: #38bdf8; color: #020617;
            border: none; border-radius: 5px 20px 5px 20px;
            font-weight: 800; cursor: pointer; text-transform: uppercase;
            letter-spacing: 2px; transition: 0.4s;
        }

        .update-btn:hover { box-shadow: 0 0 30px #38bdf8; transform: translateY(-2px); }

    </style>
</head>
<body>
    <div class="grid-bg"></div>

    <div class="reset-card">
        <h2>RESET KEY</h2>
        <p style="color:rgba(255,255,255,0.6); font-size:12px; margin-bottom:30px;">
            Target: <%= session.getAttribute("resetEmail") %>
        </p>
        
        <form action="update_password.jsp" method="post">
            <div class="input-box">
                <input type="password" name="newPassword" id="newPass" placeholder="NEW_SECURITY_KEY" required>
                <i class="fa-solid fa-eye toggle-pass" onclick="toggle('newPass', this)"></i>
            </div>
            
            <div class="input-box">
                <input type="password" name="confirmPassword" id="confirmPass" placeholder="CONFIRM_KEY" required>
                <i class="fa-solid fa-eye toggle-pass" onclick="toggle('confirmPass', this)"></i>
            </div>
            
            <button type="submit" class="update-btn">Update Protocol</button>
        </form>
    </div>

    <script>
        function toggle(id, el) {
            const input = document.getElementById(id);
            if (input.type === "password") {
                input.type = "text";
                el.classList.replace("fa-eye", "fa-eye-slash");
            } else {
                input.type = "password";
                el.classList.replace("fa-eye-slash", "fa-eye");
            }
        }
    </script>
</body>
</html>