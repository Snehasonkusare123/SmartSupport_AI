<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <title>SmartSupport | Authorize Profile</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
       body { 
   			 background: #020617; 
   			 color: white; 
   			 min-height: 100vh;
   			 display: flex;
   			 flex-direction: column; 
   			 justify-content: space-between; 
   			 align-items: center;
   			 overflow-x: hidden; 
   			 overflow-y: auto;   
   			 position: relative;
   			 margin: 0;
        }

        #particleCanvas { position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: 1; pointer-events: none; }

        .cyber-card {
   			 margin: 100px 0 50px 0; 
   			 position: relative;
  			  z-index: 10;
   			 width: 420px;
   			 background: rgba(15, 23, 42, 0.4);
   			 backdrop-filter: blur(40px) saturate(180%);
   			 border: 2px solid rgba(56, 189, 248, 0.3);
   			 border-radius: 40px 5px 40px 5px; 
   			 padding: 50px 40px;
   			 box-shadow: 0 0 60px rgba(0, 0, 0, 0.6), inset 0 0 30px rgba(56, 189, 248, 0.1);
        }

        .icon-header {
            width: 80px; height: 80px;
            background: #020617;
            border: 3px solid #38bdf8;
            border-radius: 50%;
            margin: -95px auto 25px;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 0 30px rgba(56, 189, 248, 0.5);
            overflow: hidden; 
        }

        .icon-header img { 
            width: 100%; 
            height: 100%; 
            object-fit: contain; 
        }

        h2 { 
            font-family: 'Orbitron', sans-serif; 
            color: #fff; 
            text-align: center; 
            font-size: 20px; 
            margin-bottom: 35px;
            letter-spacing: 3px;
            text-transform: uppercase;
        }

        .cyber-input { margin-bottom: 25px; position: relative; }
        .cyber-input input, .cyber-input select {
            width: 100%;
            padding: 15px;
            background: transparent;
            border: none;
            border-bottom: 2px solid rgba(255, 255, 255, 0.1);
            color: white;
            font-size: 15px;
            outline: none;
            transition: 0.4s;
        }

        .cyber-input select option {
            background: #0f172a;
            color: #38bdf8;
        }

        .cyber-input label {
            position: absolute;
            left: 0; top: 15px;
            color: rgba(255, 255, 255, 0.4);
            transition: 0.4s;
            pointer-events: none;
            text-transform: uppercase;
            font-size: 12px;
            font-weight: 800;
        }

        .cyber-input input:focus ~ label,
        .cyber-input input:valid ~ label,
        .cyber-input select:focus ~ label,
        .cyber-input select:valid ~ label {
            top: -15px;
            color: #38bdf8;
            font-size: 10px;
        }

        .cyber-input input:focus { border-bottom-color: #38bdf8; }

        .btn-neon {
            width: 100%;
            padding: 16px;
            background: linear-gradient(90deg, #38bdf8, #818cf8);
            color: #020617;
            border: none;
            border-radius: 5px 20px 5px 20px;
            font-weight: 800;
            cursor: pointer;
            transition: 0.5s;
            text-transform: uppercase;
            letter-spacing: 2px;
            font-size: 14px;
        }

        .btn-neon:hover {
            transform: scale(1.02);
            box-shadow: 0 0 30px #38bdf8;
            filter: brightness(1.2);
        }

        .links { text-align: center; margin-top: 30px; font-size: 12px; color: #94a3b8; }
        .links a { color: #38bdf8; text-decoration: none; font-weight: bold; }

    </style>
</head>
<body>

    <canvas id="particleCanvas"></canvas>

    <div class="cyber-card">
        <div class="icon-header">
            <img src="<%= request.getContextPath() %>/images/image_0.png" alt="Authorized User">
        </div>
        
        <h2>Initialize Profile</h2>

       <form action="registrationproces.jsp" method="post" autocomplete="off">

            <div class="cyber-input">
                <input type="text" name="fullName" required autocomplete="off">
                <label>Full Name</label>
            </div>

            <div class="cyber-input">
                <input type="email" name="email" required autocomplete="off">
                <label>Mail</label>
            </div>

            <div class="cyber-input">
                <select name="gender" required>
                    <option value="" disabled selected hidden></option>
                    <option value="Male">Male</option>
                    <option value="Female">Female</option>
                    <option value="Other">Other</option>
                </select>
                <label>Gender</label>
            </div>

            <div class="cyber-input">
                <input type="password" name="password" required autocomplete="new-password">
                <label>Password</label>
            </div>

            <button type="submit" class="btn-neon">Authorize System ✓</button>

        </form>
        <div class="links">
            Active session detected? <a href="login.jsp">Login Here</a>
        </div>
    </div>

    <script>
 // ✅ Updated Popup Logic: User Name + Registration Success
    const urlParams = new URLSearchParams(window.location.search);
    
    if (urlParams.get('regSuccess') === '1') {
       
        const userName = urlParams.get('uName') || 'User';

        Swal.fire({
            title: 'Hello, ' + userName + '!',
            html: '<p style="color:#38bdf8; font-size:18px; font-weight:bold; margin-top:10px;">Your Registration Successful!</p>',
            icon: 'success',
            background: '#0f172a',
            color: '#fff',
            confirmButtonColor: '#38bdf8',
            confirmButtonText: 'Proceed to Login',
            showClass: {
                popup: 'animate__animated animate__fadeInDown'
            }
        }).then((result) => {
            if (result.isConfirmed) {
                window.location.href = 'login.jsp';
            }
        });
    }

        // --- Particle Animation (Original Code Preserved) ---
        const canvas = document.getElementById('particleCanvas');
        const ctx = canvas.getContext('2d');
        let mouse = { x: null, y: null, radius: 120 };

        window.addEventListener('mousemove', (e) => { mouse.x = e.x; mouse.y = e.y; });

        function resize() { canvas.width = window.innerWidth; canvas.height = window.innerHeight; }
        window.addEventListener('resize', resize);
        resize();

        let particles = [];
        class Particle {
            constructor() {
                this.x = Math.random() * canvas.width;
                this.y = Math.random() * canvas.height;
                this.size = Math.random() * 2 + 1;
                this.baseX = this.x;
                this.baseY = this.y;
                this.density = (Math.random() * 30) + 1;
            }
            draw() {
                ctx.fillStyle = 'rgba(56, 189, 248, 0.6)';
                ctx.beginPath(); ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2); ctx.fill();
            }
            update() {
                let dx = mouse.x - this.x;
                let dy = mouse.y - this.y;
                let distance = Math.sqrt(dx * dx + dy * dy);
                let forceDirectionX = dx / distance;
                let forceDirectionY = dy / distance;
                let maxDistance = mouse.radius;
                let force = (maxDistance - distance) / maxDistance;
                let directionX = forceDirectionX * force * this.density;
                let directionY = forceDirectionY * force * this.density;

                if (distance < mouse.radius) {
                    this.x -= directionX;
                    this.y -= directionY;
                } else {
                    if (this.x !== this.baseX) {
                        let dx = this.x - this.baseX;
                        this.x -= dx / 15;
                    }
                    if (this.y !== this.baseY) {
                        let dy = this.y - this.baseY;
                        this.y -= dy / 15;
                    }
                }
            }
        }
        function init() { for (let i = 0; i < 180; i++) { particles.push(new Particle()); } }
        function animate() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            particles.forEach(p => { p.update(); p.draw(); });
            requestAnimationFrame(animate);
        }
        init(); animate();
    </script>
    
    <div style="width: 100%; position: relative; z-index: 30;">
        <%@ include file="footer.jsp" %>
    </div>
    
</body>
</html>