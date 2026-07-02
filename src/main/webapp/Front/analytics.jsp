<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="header.jsp" %>

<%
    // ✅ Live Data Fetching Logic
    int total = 0, solved = 0, pending = 0, assigned = 0;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
        Statement st = con.createStatement();

        // 1. Total Tickets
        ResultSet rs1 = st.executeQuery("SELECT COUNT(*) FROM complaints");
        if(rs1.next()) total = rs1.getInt(1);

        // 2. Solved History
        ResultSet rs2 = st.executeQuery("SELECT COUNT(*) FROM complaints WHERE status='Solved'");
        if(rs2.next()) solved = rs2.getInt(1);

        // 3. New Pending
        ResultSet rs3 = st.executeQuery("SELECT COUNT(*) FROM complaints WHERE status='Pending'");
        if(rs3.next()) pending = rs3.getInt(1);

        // 4. Assigned / In-Progress
        ResultSet rs4 = st.executeQuery("SELECT COUNT(*) FROM complaints WHERE status='In-Progress'");
        if(rs4.next()) assigned = rs4.getInt(1);
        
        con.close();
    } catch (Exception e) { e.printStackTrace(); }
%>

<!DOCTYPE html>
<html>
<head>
    <title>SmartSupport | Analytics Hub</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
        body { 
            background: #030712; 
            color: #f1f5f9; 
            padding-top: 80px;
            min-height: 100vh;
            position: relative;
            overflow-x: hidden;
        }

        /* 🔥 ANIMATION OVER CONTENT: Z-index varti kela ahe */
        #bg-canvas {
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            z-index: -99; /* Content chya varun animation disel */
            pointer-events: none; /* Animation mule buttons block honar nahit */
        }

        .dashboard-container { 
            max-width: 1100px; margin: 0 auto; padding: 20px; 
            position: relative; z-index: 10; 
        }

        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 15px; margin-bottom: 30px; }

        .stat-card { 
            background: rgba(255, 255, 255, 0.03); border: 1px solid rgba(255, 255, 255, 0.1); 
            border-radius: 15px; padding: 20px; text-align: center; backdrop-filter: blur(10px);
        }

        .stat-card h3 { font-size: 10px; color: #38bdf8; text-transform: uppercase; margin-bottom: 5px; font-family: 'Orbitron'; }
        .stat-card .value { font-size: 24px; font-weight: 800; }

        .charts-grid { display: grid; grid-template-columns: 1.5fr 1fr; gap: 20px; }

        .chart-box { 
            background: rgba(15, 23, 42, 0.8); border: 1px solid rgba(255, 255, 255, 0.05); 
            border-radius: 20px; padding: 25px; height: 380px; backdrop-filter: blur(5px);
        }

        .chart-box h2 { font-size: 16px; margin-bottom: 20px; color: #38bdf8; font-family: 'Orbitron'; border-bottom: 1px solid rgba(255,255,255,0.1); padding-bottom: 10px; }
        canvas { width: 100% !important; height: 260px !important; position: relative; z-index: 5; }

    </style>
</head>
<body>

<canvas id="bg-canvas"></canvas>

<div class="dashboard-container">
    
    <div style="margin-bottom: 30px;">
        <h1 style="font-size: 32px; font-family: 'Orbitron';">Constituency Analytics</h1>
        <p style="color: #94a3b8;">Live monitoring of system performance and ticket resolution.</p>
    </div>

    <div class="stats-grid">
        <div class="stat-card"><h3>Total</h3><div class="value"><%= total %></div></div>
        <div class="stat-card"><h3>Pending</h3><div class="value" style="color: #ef4444;"><%= pending %></div></div>
        <div class="stat-card"><h3>In-Progress</h3><div class="value" style="color: #fbbf24;"><%= assigned %></div></div>
        <div class="stat-card"><h3>Solved</h3><div class="value" style="color: #22c55e;"><%= solved %></div></div>
    </div>

    <div class="charts-grid">
        <div class="chart-box">
            <h2>System Status Overview</h2>
            <canvas id="mainBarChart"></canvas>
        </div>

        <div class="chart-box">
            <h2>Resolution Distribution</h2>
            <canvas id="mainDoughnutChart"></canvas>
        </div>
    </div>
</div>

<script>
// ===== PARTICLE ANIMATION (NOW ON TOP) =====
const canvas = document.getElementById('bg-canvas');
const ctx = canvas.getContext('2d');
let particles = [];

function resize() { canvas.width = window.innerWidth; canvas.height = window.innerHeight; }

class Particle {
    constructor() {
        this.x = Math.random() * canvas.width;
        this.y = Math.random() * canvas.height;
        this.size = 1.5;
        this.speedX = Math.random() * 0.4 - 0.2;
        this.speedY = Math.random() * 0.4 - 0.2;
    }
    update() {
        this.x += this.speedX; this.y += this.speedY;
        if (this.x > canvas.width || this.x < 0) this.speedX *= -1;
        if (this.y > canvas.height || this.y < 0) this.speedY *= -1;
    }
    draw() {
        ctx.fillStyle = 'rgba(56, 189, 248, 0.4)';
        ctx.beginPath(); ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2); ctx.fill();
    }
}

function connect() {
    for (let a = 0; a < particles.length; a++) {
        for (let b = a; b < particles.length; b++) {
            let dx = particles[a].x - particles[b].x;
            let dy = particles[a].y - particles[b].y;
            let dist = dx * dx + dy * dy;
            if (dist < 15000) {
                ctx.strokeStyle = 'rgba(56, 189, 248, 0.05)';
                ctx.lineWidth = 1;
                ctx.beginPath(); ctx.moveTo(particles[a].x, particles[a].y); ctx.lineTo(particles[b].x, particles[b].y); ctx.stroke();
            }
        }
    }
}

function init() { resize(); particles = []; for (let i = 0; i < 100; i++) particles.push(new Particle()); }
function animate() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    particles.forEach(p => { p.update(); p.draw(); });
    connect();
    requestAnimationFrame(animate);
}
window.addEventListener('resize', init);
init(); animate();

// ===== ✅ LIVE CHARTS SYNC =====
const commonOptions = {
    responsive: true,
    maintainAspectRatio: false,
    plugins: { legend: { labels: { color: '#94a3b8', font: { family: 'Plus Jakarta Sans' } } } }
};

// 1. Bar Chart (Total, Pending, Assigned, Solved)
new Chart(document.getElementById('mainBarChart'), {
    type: 'bar',
    data: {
        labels: ['Total', 'Pending', 'In-Progress', 'Solved'],
        datasets: [{
            label: 'System Statistics',
            data: [<%= total %>, <%= pending %>, <%= assigned %>, <%= solved %>],
            backgroundColor: ['#38bdf8', '#ef4444', '#fbbf24', '#22c55e'],
            borderRadius: 10
        }]
    },
    options: {
        ...commonOptions,
        scales: {
            y: { grid: { color: 'rgba(255,255,255,0.05)' }, ticks: { color: '#64748b' } },
            x: { grid: { display: false }, ticks: { color: '#64748b' } }
        }
    }
});

// 2. Doughnut Chart (All 4 Status)
new Chart(document.getElementById('mainDoughnutChart'), {
    type: 'doughnut',
    data: {
        labels: ['Pending', 'In-Progress', 'Solved'],
        datasets: [{
            data: [<%= pending %>, <%= assigned %>, <%= solved %>],
            backgroundColor: ['#ef4444', '#fbbf24', '#22c55e'],
            borderWidth: 0,
            hoverOffset: 15
        }]
    },
    options: commonOptions
});
</script>

<div style="margin-top: 50px; position: relative; z-index: 10;">
    <%@ include file="footer.jsp" %>
</div>
</body>
</html>