<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="../Front/header.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Dept Registration | SmartSupport AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        body { background: #020617; min-height: 100vh; display: flex; flex-direction: column; justify-content: space-between; align-items: center; overflow-x: hidden; position: relative; }

        /* --- 🔥 AUTOCOMPLETE FIX: पांढरे डब्बे घालवण्यासाठी --- */
        input:-webkit-autofill,
        input:-webkit-autofill:hover, 
        input:-webkit-autofill:focus, 
        input:-webkit-autofill:active{
            -webkit-box-shadow: 0 0 0 30px #0f172a inset !important;
            -webkit-text-fill-color: white !important;
            transition: background-color 5000s ease-in-out 0s;
        }

        .bg-layer { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: url('<%= request.getContextPath() %>/images/admin2.jpg') no-repeat center center; background-size: cover; opacity: 0.25; z-index: -3; }
        #particleCanvas { position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: 5; pointer-events: none; }
        .reg-box-wrapper { position: relative; margin-top: 120px; margin-bottom: 60px; padding: 3px; overflow: hidden; border-radius: 40px 5px 40px 5px; z-index: 10; }
        .reg-box-wrapper::before { content: ""; position: absolute; width: 200%; height: 200%; background: conic-gradient(from 0deg, transparent 20%, #38bdf8, #6366f1, transparent 80%); top: -50%; left: -50%; animation: rotateLine 4s linear infinite; z-index: -1; }
        @keyframes rotateLine { from { transform: rotate(0deg); } to { transform: rotate(360deg); } }
        .reg-box { background: rgba(15, 23, 42, 0.95); backdrop-filter: blur(25px); padding: 45px 40px; border-radius: 38px 4px 38px 4px; width: 450px; text-align: center; border: 1px solid rgba(56, 189, 248, 0.1); }
        h2 { font-family: 'Orbitron', sans-serif; letter-spacing: 3px; margin-bottom: 30px; color: #38bdf8; text-transform: uppercase; text-shadow: 0 0 15px rgba(56, 189, 248, 0.5); }
        .form-group { margin-bottom: 20px; text-align: left; }
        label { display: block; font-size: 11px; color: #94a3b8; margin-bottom: 8px; text-transform: uppercase; font-weight: 800; }
        .form-group input, .form-group select { width: 100%; padding: 12px 5px; border: none; border-bottom: 2px solid rgba(56, 189, 248, 0.2); background: transparent; color: white; font-size: 14px; outline: none; transition: 0.3s; }
        select option { background: #0f172a; color: white; }
        .form-group input:focus, .form-group select:focus { border-bottom-color: #38bdf8; background: rgba(56, 189, 248, 0.05); padding-left: 10px; }
        .btn-reg { width: 100%; padding: 16px; background: linear-gradient(135deg, #38bdf8, #2563eb); border: none; border-radius: 5px 25px 5px 25px; font-weight: 800; cursor: pointer; color: white; text-transform: uppercase; letter-spacing: 1px; transition: 0.4s; margin-top: 15px; }
        .btn-reg:hover { box-shadow: 0 0 30px rgba(56, 189, 248, 0.6); transform: translateY(-2px); }
        .login-link { color: #38bdf8; text-decoration: none; font-size: 13px; font-weight: 700; }
    </style>
</head>

<body>

<div class="bg-layer"></div>
<canvas id="particleCanvas"></canvas>

<div class="reg-box-wrapper">
    <div class="reg-box">
        <h2>Dept Registration</h2>
        
        <%-- ✅ Form मध्ये autocomplete="off" जोडले आहे --%>
        <form action="<%= request.getContextPath() %>/DeptRegistrationServlet" method="post" autocomplete="off">
            <div class="form-group">
                <label>Select Department Authority</label>
                <select name="dept_name" required>
                    <option value="" disabled selected>-- Choose Department --</option>
                    <option value="Municipal">Mahanagarpalika (Municipal)</option>
                    <option value="Electricity">MSEB (Electricity)</option>
                    <option value="Water">Water Supply Dept</option>
                    <option value="Police">Cyber / Local Police</option>
                    <option value="Health">Public Health / Hospital</option>
                    <option value="Transport">ST / Public Transport</option>
                    <option value="Education">Education Department</option>
                    <option value="Agriculture">Agriculture / Farming</option>
                    <option value="Environment">Forest & Environment</option>
                </select>
            </div>
            
            <div class="form-group">
                <label>Department ID</label>
                <input type="text" name="dept_id" placeholder="e.g. DEPT_01" required autocomplete="off">
            </div>

            <div class="form-group">
                <label>Head of Department Name</label>
                <input type="text" name="dept_head" placeholder="e.g. Miss.Sneha Sonkusare" required autocomplete="off">
            </div>

            <div class="form-group">
                <label>Official Email ID (For Login)</label>
                <%-- ✅ Auto-fill रोखण्यासाठी नवीन व्हॅल्यू --%>
                <input type="email" name="email" placeholder="official@dept.com" required autocomplete="new-email">
            </div>

            <div class="form-group">
                <label>Create Password</label>
                <%-- ✅ Auto-fill रोखण्यासाठी नवीन व्हॅल्यू --%>
                <input type="password" name="password" placeholder="••••••••" required autocomplete="new-password">
            </div>

            <button type="submit" class="btn-reg">Register Authority ✓</button>
        </form>

        <div style="margin-top: 25px;">
            <span style="color: #64748b; font-size: 13px;">Already registered?</span>
            <a href="dept_login.jsp" class="login-link"> Login Here</a>
        </div>
    </div>
</div>

<div style="width: 100%; position: relative; z-index: 30;">
    <%@ include file="../Front/footer.jsp" %>
</div>

<script>
    // --- 🚨 SUCCESS/ERROR POPUP LOGIC ---
    const urlParams = new URLSearchParams(window.location.search);
    if (urlParams.has('status')) {
        const status = urlParams.get('status');
        if (status === 'success') {
            Swal.fire({
                icon: 'success',
                title: 'Registration Successful!',
                text: 'Department Authority has been registered. Please login to continue.',
                background: '#0f172a',
                color: '#fff',
                confirmButtonColor: '#38bdf8'
            }).then((result) => {
                if (result.isConfirmed) {
                    window.location.href = "dept_login.jsp";
                }
            });
        } else if (status === 'error') {
            Swal.fire({
                icon: 'error',
                title: 'Registration Failed',
                text: 'Something went wrong while saving to database.',
                background: '#0f172a',
                color: '#fff',
                confirmButtonColor: '#ef4444'
            });
        }
    }

    // Particle Animation Logic
    const canvas = document.getElementById('particleCanvas');
    const ctx = canvas.getContext('2d');
    let particles = [];
    function resize() { canvas.width = window.innerWidth; canvas.height = window.innerHeight; }
    window.addEventListener('resize', resize);
    resize();

    class Particle {
        constructor() { this.reset(); }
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
            ctx.fillStyle = 'rgba(56, 189, 248, ' + this.opacity + ')'; 
            ctx.beginPath(); 
            ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2); 
            ctx.fill(); 
        }
    }

    function init() { for (let i = 0; i < 100; i++) particles.push(new Particle()); }
    function animate() { ctx.clearRect(0, 0, canvas.width, canvas.height); particles.forEach(p => { p.update(); p.draw(); }); requestAnimationFrame(animate); }
    init(); animate();
</script>

</body>
</html>