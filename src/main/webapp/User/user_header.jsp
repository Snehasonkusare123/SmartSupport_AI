<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@500;700;900&family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

<style>
   
    .nav-wrapper {
        position: fixed;
        top: 0; left: 0; width: 100%; height: 75px; z-index: 1000;
        background: rgba(3, 7, 18, 0.98); 
        backdrop-filter: blur(20px);
        border-bottom: 2px solid rgba(255, 107, 107, 0.2);
        display: flex; align-items: center; justify-content: space-between; 
        padding: 0 3%; box-shadow: 0 10px 30px rgba(0,0,0,0.8); box-sizing: border-box; 
    }
    
    .logo {
        color: #38bdf8; font-family: 'Orbitron', sans-serif; font-size: 18px;
        font-weight: 700; text-decoration: none; text-shadow: 0 0 10px #38bdf8;
    }
    .logo span { color: white; }
    
    .nav-links { display: flex; align-items: center; gap: 20px; flex-wrap: nowrap; }
    .nav-links a {
        color: #ff6b6b; text-decoration: none; font-size: 11px; font-weight: 800;
        padding: 10px 8px; transition: 0.3s; text-transform: uppercase;
        letter-spacing: 1px; white-space: nowrap;
    }

    .logout-special {
        background: rgba(255, 107, 107, 0.1) !important;
        padding: 8px 15px !important;
        border: 1px solid #ff6b6b; border-radius: 4px;
        display: flex; align-items: center; gap: 5px; cursor: pointer;
        color: #ff6b6b; font-size: 11px; font-weight: 800; text-transform: uppercase;
    }

   
    .smart-logout-overlay {
        display: none;
        position: fixed;
        z-index: 9999;
        left: 0; top: 0; width: 100%; height: 100%;
        background: rgba(2, 6, 23, 0.95);
        backdrop-filter: blur(12px);
    }

    .smart-modal-box {
        position: relative;
        background: linear-gradient(145deg, #0f172a 0%, #020617 100%);
        margin: 12% auto;
        padding: 45px;
        width: 480px; 
        border-radius: 4px; /* Sharp professional look */
        border: 1px solid rgba(56, 189, 248, 0.2); /* Cyan border like logo */
        text-align: center;
        box-shadow: 0 0 40px rgba(56, 189, 248, 0.1);
        animation: cyberPop 0.4s ease-out;
    }

    /* Decorative Corners (Unique Element) */
    .smart-modal-box::before, .smart-modal-box::after {
        content: ''; position: absolute; width: 20px; height: 20px; border: 2px solid #38bdf8;
    }
    .smart-modal-box::before { top: -2px; left: -2px; border-right: 0; border-bottom: 0; }
    .smart-modal-box::after { bottom: -2px; right: -2px; border-left: 0; border-top: 0; }

    .modal-icon-header {
        font-size: 50px;
        color: #ff6b6b;
        margin-bottom: 20px;
        filter: drop-shadow(0 0 10px rgba(255, 107, 107, 0.5));
    }

    .smart-modal-box h2 {
        color: #fff;
        font-family: 'Orbitron', sans-serif;
        font-size: 22px;
        letter-spacing: 3px;
        margin-bottom: 15px;
        text-transform: uppercase;
    }

    .smart-modal-box p {
        color: #94a3b8;
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-size: 15px;
        margin-bottom: 35px;
        line-height: 1.6;
        border-left: 3px solid #ff6b6b;
        padding-left: 15px;
        text-align: left;
    }

    .smart-action-area {
        display: flex;
        justify-content: center;
        gap: 25px;
    }

    /* Premium Glow Buttons */
    .btn-exit-confirm {
        background: #ff6b6b;
        color: white;
        padding: 14px 40px;
        text-decoration: none;
        font-family: 'Orbitron', sans-serif;
        font-weight: 700;
        font-size: 13px;
        border-radius: 2px;
        transition: 0.3s;
        box-shadow: 4px 4px 0px #7a1c1c;
    }

    .btn-stay-back {
        background: transparent;
        color: #38bdf8;
        padding: 14px 40px;
        font-family: 'Orbitron', sans-serif;
        font-weight: 700;
        font-size: 13px;
        border: 1px solid #38bdf8;
        border-radius: 2px;
        cursor: pointer;
        transition: 0.3s;
    }

    .btn-exit-confirm:hover { transform: translate(-2px, -2px); box-shadow: 6px 6px 0px #7a1c1c; background: #ee5253; }
    .btn-stay-back:hover { background: rgba(56, 189, 248, 0.1); color: #fff; box-shadow: 0 0 15px rgba(56, 189, 248, 0.3); }

    @keyframes cyberPop {
        0% { transform: scale(0.9); opacity: 0; }
        100% { transform: scale(1); opacity: 1; }
    }

    .scanner-line {
        position: absolute; bottom: 0; left: 0; width: 100%; height: 2px;
        background: rgba(255, 107, 107, 0.1); overflow: hidden;
    }
    .scanner-line::after {
        content: ''; position: absolute; top: 0; left: -100%; width: 40%; height: 100%;
        background: linear-gradient(90deg, transparent, #ff6b6b, transparent);
        animation: scanMove 2.5s infinite linear;
    }
    @keyframes scanMove { 0% { left: -50%; } 100% { left: 100%; } }
</style>
</head>

<body>
<<header class="nav-wrapper">
    <a href="<%= request.getContextPath() %>/User/user_home.jsp" class="logo">SmartSupport <span>AI</span></a>

    <div class="nav-links">
        
        <a href="<%= request.getContextPath() %>/User/user_home.jsp">
            <i class="fas fa-home"></i> HOME
        </a>
        
        <div class="logout-special" onclick="openLogoutUI()">
            <i class="fas fa-power-off"></i> LOGOUT
        </div>
    </div>
    
    <div class="scanner-line"></div>
</header>

<div id="logoutOverlay" class="smart-logout-overlay">
    <div class="smart-modal-box">
        <div class="modal-icon-header">
            <i class="fas fa-shield-alt"></i> </div>
        <h2>AUTHENTICATION EXIT</h2>
        <p>System is ready to terminate your secure session. Any unsaved data in the AI cache might be cleared.</p>
        
        <div class="smart-action-area">
           <a href="logoutpop.jsp" class="btn-exit-confirm">
   			<i class="fas fa-door-open"></i> CONFIRM EXIT
		</a>
            <button class="btn-stay-back" onclick="closeLogoutUI()">
               <i class="fas fa-redo"></i> RETURN
            </button>
        </div>
    </div>
</div>

<div style="margin-top: 75px;"></div>

<script>
    function openLogoutUI() {
        document.getElementById('logoutOverlay').style.display = 'block';
        document.body.style.overflow = 'hidden'; 
    }

    function closeLogoutUI() {
        document.getElementById('logoutOverlay').style.display = 'none';
        document.body.style.overflow = 'auto'; 
    }

    window.onclick = function(event) {
        let overlay = document.getElementById('logoutOverlay');
        if (event.target == overlay) {
            closeLogoutUI();
        }
    }
</script>

</body>
</html>