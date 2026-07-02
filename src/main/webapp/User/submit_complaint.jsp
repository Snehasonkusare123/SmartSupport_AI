<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="user_header.jsp" %>

<%
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        response.sendRedirect(request.getContextPath() + "/Front/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Submit Complaint | SmartSupport AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@600&family=Plus+Jakarta+Sans:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    
    
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css"/>
    
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
        body { 
            background: #020617; 
            color: white; 
            min-height: 100vh;
            overflow-x: hidden;
            position: relative;
        }

        /* --- 🔥 UNIQUE NEBULA & COSMIC ANIMATION --- */
        #nebula-canvas {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            z-index: -1;
            pointer-events: none;
        }

        .nebula-overlay {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: radial-gradient(circle at 50% 50%, rgba(56, 189, 248, 0.1), transparent 70%);
            z-index: -1;
            animation: pulseNebula 8s ease-in-out infinite alternate;
        }

        @keyframes pulseNebula {
            from { opacity: 0.3; transform: scale(1); }
            to { opacity: 0.7; transform: scale(1.2); }
        }

        /* --- Background Image --- */
        body::before {
            content: "";
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: url('<%= request.getContextPath() %>/images/user_backgra.jpg') no-repeat center center;
            background-size: cover;
            opacity: 0.2;
            z-index: -2;
            filter: brightness(0.4) contrast(1.2);
        }

        .form-container {
            max-width: 850px;
            margin: 50px auto;
            padding: 40px;
            background: rgba(15, 23, 42, 0.85);
            border: 1px solid rgba(56, 189, 248, 0.3);
            border-radius: 25px;
            backdrop-filter: blur(20px);
            box-shadow: 0 25px 60px rgba(0,0,0,0.7);
            animation: slideUp 1s ease-out;
            position: relative;
            z-index: 10;
        }

        @keyframes slideUp { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }

        h2 { font-family: 'Orbitron', sans-serif; color: #38bdf8; text-align: center; margin-bottom: 30px; letter-spacing: 2px; }
        h2 span { color: white; }

        .complaint-banner-img {
            width: 100%;
            max-width: 400px;
            display: block;
            margin: 0 auto 30px;
            border-radius: 15px;
            box-shadow: 0 0 40px rgba(56, 189, 248, 0.4);
            border: 1px solid rgba(56, 189, 248, 0.2);
        }

        .form-group { margin-bottom: 20px; }
        label { display: block; margin-bottom: 8px; color: #94a3b8; font-weight: 600; font-size: 13px; text-transform: uppercase; }

        select, textarea, input[type="text"] {
            width: 100%;
            padding: 15px;
            background: rgba(2, 6, 23, 0.8);
            border: 1px solid rgba(56, 189, 248, 0.3);
            border-radius: 12px;
            color: white;
            font-size: 14px;
            transition: 0.3s;
        }

        select:focus, textarea:focus { border-color: #38bdf8; outline: none; box-shadow: 0 0 15px rgba(56, 189, 248, 0.3); }

        .media-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-top: 10px;
        }

        .upload-card {
            border: 2px dashed rgba(56, 189, 248, 0.3);
            padding: 20px;
            text-align: center;
            border-radius: 15px;
            cursor: pointer;
            transition: 0.3s;
            position: relative;
        }

        .upload-card:hover { border-color: #38bdf8; background: rgba(56, 189, 248, 0.1); }
        .upload-card i { font-size: 30px; color: #38bdf8; margin-bottom: 10px; display: block; }
        .upload-card input[type="file"] { position: absolute; top: 0; left: 0; width: 100%; height: 100%; opacity: 0; cursor: pointer; }

        .btn-submit {
            width: 100%;
            padding: 18px;
            background: linear-gradient(135deg, #38bdf8, #2563eb);
            border: none;
            border-radius: 12px;
            color: white;
            font-family: 'Orbitron', sans-serif;
            font-weight: bold;
            font-size: 16px;
            margin-top: 30px;
            cursor: pointer;
            transition: 0.4s;
            text-transform: uppercase;
            letter-spacing: 2px;
        }

        .btn-submit:hover { transform: translateY(-5px); box-shadow: 0 20px 40px rgba(37, 99, 235, 0.5); }
        
    </style>
</head>
<body>

<div class="nebula-overlay"></div>
<canvas id="nebula-canvas"></canvas>

<div class="form-container">
    <h2><i class="fas fa-edit"></i> LOG <span>COMPLAINT</span></h2>

    <img src="<%= request.getContextPath() %>/images/user_complent.png" alt="Complaint System" class="complaint-banner-img">
    
    <form id="complaintForm" action="<%= request.getContextPath() %>/User/SubmitComplaint" method="post" enctype="multipart/form-data">
        
        <div class="form-group">
            <label>Select Authority / Domain</label>
            <select id="domain" name="domain" onchange="updateSubCategories()" required>
                <option value="">-- Choose Department --</option>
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
            <label>Nature of Complaint</label>
            <select id="category" name="category" required>
                <option value="">-- Select Department First --</option>
            </select>
        </div>

        <div class="form-group">
            <label>Explain your issue</label>
            <textarea name="description" rows="5" placeholder="Provide details here..." required></textarea>
        </div>

        <div class="media-grid">
            <div class="upload-card">
                <i class="fas fa-camera"></i>
                <p id="photo-label" style="font-size: 12px;">Upload Photos (Max 3)</p>
                <input type="file" id="complaint_photo" name="complaint_photo" accept="image/*" multiple onchange="checkFileLimit(this)">
            </div>
            <div class="upload-card">
                <i class="fas fa-microphone"></i>
                <p style="font-size: 12px;">Record / Upload Audio</p>
                <input type="file" name="complaint_audio" accept="audio/*">
            </div>
        </div>

        <button type="submit" class="btn-submit">Initialize Submission ✓</button>
    </form>
</div>

<script>
// --- फोटोची मर्यादा ३ ठेवण्यासाठी स्क्रिप्ट ---
function checkFileLimit(input) {
    if (input.files.length > 3) {
        Swal.fire({
            icon: 'error',
            title: 'Limit Exceeded',
            text: 'You can only upload a maximum of 3 photos.',
            background: '#0f172a',
            color: '#fff',
            confirmButtonColor: '#38bdf8'
        });
        input.value = ""; // निवडलेले फोटो क्लिअर करा
        document.getElementById("photo-label").innerText = "Upload Photos (Max 3)";
    } else {
        document.getElementById("photo-label").innerText = input.files.length + " Photo(s) Selected";
    }
}

const urlParams = new URLSearchParams(window.location.search);

if (urlParams.get('compSuccess') === '1') {
	const title = "<%= request.getParameter("title") != null ? request.getParameter("title") : "Complaint" %>";
    const userName = "<%= (session.getAttribute("userName") != null) ? session.getAttribute("userName") : "User" %>";

    Swal.fire({
        title: '<span style="font-family:Orbitron; color:#38bdf8; font-size:22px;">COMPLAINT SUBMITTED!</span>',
        html: `
            <div style="color:#cbd5e1; font-size:15px; margin-top:10px; line-height:1.6;">
                Hello <b style="color:white;">${userName}</b>, <br>
                Your complaint regarding <span style=</span> <br> 
                has been successfully recorded in our system.
            </div>
        `,
        icon: 'success',
        background: '#0f172a',
        color: '#fff',
        showConfirmButton: true,
        confirmButtonColor: '#38bdf8',
        confirmButtonText: '<i class="fas fa-th-large"></i> Go to Dashboard',
        showCancelButton: true,
        cancelButtonColor: 'rgba(255,255,255,0.1)',
        cancelButtonText: 'Submit Another',
        backdrop: `rgba(2, 6, 23, 0.9)`,
        showClass: { popup: 'animate__animated animate__zoomIn' }
    }).then((result) => {
        if (result.isConfirmed) {
            window.location.href = 'user_home.jsp'; 
        } else {
            window.location.href = 'submit_complaint.jsp'; 
        }
    });
}

    // --- NEBULA ANIMATION SCRIPT ---
    const canvas = document.getElementById('nebula-canvas');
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
            this.size = Math.random() * 4 + 1;
            this.speedX = (Math.random() - 0.5) * 0.5;
            this.speedY = (Math.random() - 0.5) * 0.5;
            this.alpha = Math.random() * 0.5;
        }
        update() {
            this.x += this.speedX;
            this.y += this.speedY;
            if (this.x < 0 || this.x > canvas.width || this.y < 0 || this.y > canvas.height) {
                this.reset();
            }
        }
        draw() {
            ctx.shadowBlur = 15;
            ctx.shadowColor = '#38bdf8';   
            ctx.fillStyle = "rgba(56, 189, 248, " + this.alpha + ")";
            ctx.beginPath();
            ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2);
            ctx.fill();
        }
    }

    function init() {
        for (let i = 0; i < 60; i++) {
            particles.push(new Particle());
        }
    }

    function animate() {
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        particles.forEach(p => {
            p.update();
            p.draw();
        });
        requestAnimationFrame(animate);
    }
    init();
    animate();

    function updateSubCategories() {
        const domain = document.getElementById("domain").value;
        const categorySelect = document.getElementById("category");
        categorySelect.innerHTML = "";
        let options = [];

        if (domain === "Municipal") {
            options = ["Garbage Collection", "Street Lights", "Road Maintenance", "Drainage Issue"];
        } else if (domain === "Electricity") {
            options = ["Power Outage", "Wrong Billing", "Meter Problem", "Transformer Fault"];
        } else if (domain === "Water") {
            options = ["No Water Supply", "Pipe Leakage", "Dirty Water Supply"];
        } else if (domain === "Police") {
            options = ["Cyber Fraud", "Online Harassment", "Theft", "Nuisance"];
        } else if (domain === "Health") {
            options = ["Doctor Unavailability", "Medicines Not Available", "Cleanliness in Ward", "Emergency Delay"];
        } else if (domain === "Transport") {
            options = ["Bus Delay", "Rude Behavior of Staff", "Overcrowding", "Ticket Issue"];
        } else if (domain === "Education") {
            options = ["Fee Related Issue", "Scholarship Delay", "Infrastructure Problem", "Faculty Issue"];
        } else if (domain === "Agriculture") {
            options = ["Fertilizer Shortage", "Crop Insurance Delay", "Seeds Quality", "Market Price Info"];
        } else if (domain === "Environment") {
            options = ["Illegal Tree Cutting", "Noise Pollution", "Illegal Construction in Green Zone", "Air Pollution"];
        }

        if (options.length > 0) {
            options.forEach(opt => {
                let el = document.createElement("option");
                el.textContent = opt; el.value = opt;
                categorySelect.appendChild(el);
            });
        } else {
            let el = document.createElement("option");
            el.textContent = "-- Select Department First --";
            categorySelect.appendChild(el);
        }
    }
</script>

<div style="margin-top: 50px;">
    <%@ include file="../Front/footer.jsp" %>
</div>

</body>
</html>