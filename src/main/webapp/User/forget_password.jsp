<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Reset Access | SmartSupport</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        body {
            background: #020617;
            height: 100vh;
            display: flex; justify-content: center; align-items: center;
            overflow: hidden;
            background: radial-gradient(circle at center, #0f172a 0%, #020617 100%);
        }
        .reset-box {
            background: rgba(15, 23, 42, 0.7);
            backdrop-filter: blur(20px);
            padding: 50px 40px;
            border-radius: 40px 5px 40px 5px;
            width: 400px;
            text-align: center;
            border: 1px solid #ff6b6b; /* Reddish tint for security action */
            box-shadow: 0 0 50px rgba(255, 107, 107, 0.1);
            animation: fadeIn 0.8s ease-out;
        }
        @keyframes fadeIn { from { opacity: 0; transform: scale(0.9); } to { opacity: 1; transform: scale(1); } }
        h2 { font-family: 'Orbitron', sans-serif; color: #ff6b6b; margin-bottom: 25px; letter-spacing: 2px; }
        p { color: rgba(255, 255, 255, 0.6); font-size: 13px; margin-bottom: 30px; line-height: 1.6; }
        input {
            width: 100%; padding: 15px; background: transparent;
            border: none; border-bottom: 2px solid rgba(255, 255, 255, 0.1);
            color: white; outline: none; transition: 0.3s; margin-bottom: 30px;
        }
        input:focus { border-bottom-color: #ff6b6b; }
        .reset-btn {
            width: 100%; padding: 16px;
            background: #ff6b6b; color: white;
            border: none; border-radius: 5px 20px 5px 20px;
            font-weight: 800; cursor: pointer; text-transform: uppercase;
            letter-spacing: 2px; transition: 0.4s;
        }
        .reset-btn:hover { box-shadow: 0 0 30px #ff6b6b; transform: scale(1.02); }
        .back-link { margin-top: 25px; }
        a { color: #38bdf8; text-decoration: none; font-size: 13px; font-weight: 700; }
    </style>
</head>
<body>
    <div class="reset-box">
        <h2>Recover Access</h2>
        <p>Enter your registered digital mail to initiate the recovery protocol.</p>
        <form action="process_forget.jsp" method="post">
            <input type="email" name="email" placeholder="REGISTERED_EMAIL" required>
            <button type="submit" class="reset-btn">Verify Identity</button>
        </form>
        <div class="back-link">
            <a href="../Front/login.jsp">← Back to Secure Login</a>
        </div>
    </div>
</body>
</html>