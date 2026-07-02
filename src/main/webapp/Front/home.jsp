<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>
<!DOCTYPE html>
<html>
<head>
<title>Smart Complaint & AI Support</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;600;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
*{ margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; scroll-behavior: smooth; }

body{ 
    color:white; 
    overflow-x:hidden; 
    background: #020617; 
}

/* 🔥 PARTICLES BACKGROUND */
#particleCanvas{
    position:fixed;
    top:0; left:0; width:100%; height:100%;
    z-index: 1; pointer-events: none; 
}

/* HERO SECTION */
.hero{
    display:flex; align-items:center; justify-content:space-between;
    padding:80px 10%; min-height:95vh; position:relative; overflow: hidden; z-index: 5;
}

.hero::before{
    content:""; position:absolute; width:120%; height:120%; top:0; left: -250px; 
    background:url('<%= request.getContextPath() %>/images/chatbot11.jpg') no-repeat;
    background-size: cover; background-position: center; filter: brightness(0.5); z-index:-2; 
}

.hero-text{ max-width:500px; z-index: 20; }
.hero-text h1{ font-size:42px; color:#38bdf8; animation:glowText 3s infinite; }
.hero-text p{ color:#fff; margin-top:10px; font-size: 18px; font-weight: 500; }

@keyframes glowText{ 
    0%{text-shadow:0 0 5px #38bdf8;} 
    50%{text-shadow:0 0 25px #38bdf8;} 
    100%{text-shadow:0 0 5px #38bdf8;} 
}

.btn{
    display:inline-block; padding:12px 25px; background:#38bdf8; color:black;
    text-decoration:none; border-radius:8px; margin-top:15px; font-weight: 700;
    position: relative; z-index: 30; transition: 0.3s;
}
.btn:hover { transform: scale(1.05); box-shadow: 0 0 20px #38bdf8; }

.hero-img img{ width:480px; border-radius:15px; box-shadow:0 0 30px rgba(56,189,248,0.6); }

/* INFO SECTIONS */
.info-section {
    display: flex; align-items: center; justify-content: space-between;
    padding: 100px 10%; background: rgba(15, 23, 42, 0.7); backdrop-filter: blur(10px);
    position: relative; z-index: 20; border-top: 1px solid rgba(56, 189, 248, 0.2);
}
.info-text { flex: 1; padding: 20px; }
.info-text h2 { color: #38bdf8; font-size: 32px; margin-bottom: 15px; }
.info-text p { color: #cbd5e1; line-height: 1.6; font-size: 16px; }
.info-img { flex: 1; display: flex; justify-content: center; }
.info-img img { width: 90%; border-radius: 20px; box-shadow: 0 0 40px rgba(56, 189, 248, 0.3); border: 1px solid rgba(56, 189, 248, 0.1); }

/* TERMINAL STATUS */
.terminal{
    margin: 50px 10% 80px; padding:25px; background: rgba(0,0,0,0.85);
    border-left:5px solid #38bdf8; font-family:'Courier New', monospace; color:#38bdf8;
    border-radius: 0 15px 15px 0; position: relative; z-index: 25;
}

.features-section { padding: 80px 8%; background: #020617; text-align: center; }
.section-title { font-family: 'Poppins', sans-serif; color: white; font-size: 32px; margin-bottom: 50px; }
.section-title span { color: #38bdf8; }
.features-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 30px; }
.feature-card {
    background: rgba(15, 23, 42, 0.5); border: 1px solid rgba(56, 189, 248, 0.2);
    padding: 40px 30px; border-radius: 20px; position: relative; overflow: hidden;
    transition: 0.4s ease; backdrop-filter: blur(10px);
}
.feature-card:hover { transform: translateY(-10px); border-color: #38bdf8; box-shadow: 0 15px 35px rgba(56, 189, 248, 0.1); }
.feature-icon { font-size: 40px; color: #38bdf8; margin-bottom: 20px; }
.feature-card h3 { color: white; font-size: 20px; margin-bottom: 15px; }
.feature-card p { color: rgba(255, 255, 255, 0.6); font-size: 14px; line-height: 1.6; }

/* 🧠 --- ULTRA UNIQUE FUTURISTIC AI CHATBOT UI --- */

#chat-window {
    display: none;
    width: 400px;
    height: 600px;
    background: radial-gradient(circle at top left, rgba(15, 23, 42, 0.98), rgba(2, 6, 23, 1));
    border: 2px solid rgba(56, 189, 248, 0.5);
    border-radius: 30px;
    flex-direction: column;
    overflow: hidden;
    box-shadow: 0 0 40px rgba(0, 0, 0, 0.8), inset 0 0 20px rgba(56, 189, 248, 0.1);
    backdrop-filter: blur(20px);
    position: relative;
    animation: windowFade 0.4s ease;
}

@keyframes windowFade { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }

/* Cyber-Grid & Hexagon Overlay */
.chat-overlay {
    position: absolute; top: 0; left: 0; width: 100%; height: 100%;
    background-image: linear-gradient(rgba(56, 189, 248, 0.03) 1px, transparent 1px), 
                      linear-gradient(90deg, rgba(56, 189, 248, 0.03) 1px, transparent 1px);
    background-size: 30px 30px; z-index: -1; pointer-events: none;
}

/* Futuristic Toggle Button */
#chat-toggle-container {
    position: relative; width: 85px; height: 85px; cursor: pointer;
    display: flex; align-items: center; justify-content: center;
}

.outer-glow {
    position: absolute; width: 100%; height: 100%; border-radius: 50%;
    background: conic-gradient(from 0deg, transparent, #38bdf8, #9333ea, #38bdf8);
    animation: rotateGlow 3s linear infinite; filter: blur(10px); opacity: 0.8;
}

#chat-toggle-btn {
    width: 65px; height: 65px; border-radius: 50%; border: 2px solid rgba(56, 189, 248, 0.5);
    background: #020617; 
    /* --- IMAGE ADDED HERE --- */
    background-image: url('<%= request.getContextPath() %>/images/AI Chatbot LOGO.png');
    background-size: cover;
    background-position: center;
    /* ------------------------ */
    z-index: 5;
    box-shadow: inset 0 0 15px rgba(56, 189, 248, 0.4);
    display: flex; align-items: center; justify-content: center;
    transition: 0.3s;
    overflow: hidden;
}

#chat-toggle-btn:hover { transform: scale(1.1); box-shadow: 0 0 20px #38bdf8; }

.chat-header {
    background: rgba(15, 23, 42, 0.9); padding: 20px;
    border-bottom: 2px solid rgba(56, 189, 248, 0.2);
    display: flex; justify-content: space-between; align-items: center;
}

.header-status { display: flex; align-items: center; gap: 10px; font-weight: 800; color: #38bdf8; letter-spacing: 2px; font-size: 14px; }
.online-dot { width: 10px; height: 10px; background: #22c55e; border-radius: 50%; box-shadow: 0 0 10px #22c55e; animation: pulseDot 1.5s infinite; }

@keyframes pulseDot { 0%, 100% { transform: scale(1); opacity: 1; } 50% { transform: scale(1.3); opacity: 0.5; } }

#chat-display {
    flex: 1; padding: 25px; overflow-y: auto; display: flex; flex-direction: column; gap: 20px;
}
#chat-display::-webkit-scrollbar { width: 4px; }
#chat-display::-webkit-scrollbar-thumb { background: #38bdf8; border-radius: 10px; }

.bot-msg {
    align-self: flex-start; background: rgba(56, 189, 248, 0.08); border: 1px solid rgba(56, 189, 248, 0.3);
    padding: 15px; border-radius: 20px 20px 20px 5px; color: #e2e8f0; font-size: 13.5px;
    box-shadow: 5px 5px 15px rgba(0,0,0,0.2); line-height: 1.5; max-width: 85%;
}

.user-msg {
    align-self: flex-end; background: linear-gradient(135deg, #38bdf8, #2563eb);
    padding: 15px; border-radius: 20px 20px 5px 20px; color: white; font-size: 13.5px;
    font-weight: 600; box-shadow: 0 10px 20px rgba(37, 99, 235, 0.3); max-width: 85%;
}

.chat-input-area {
    padding: 25px; background: rgba(15, 23, 42, 0.95); border-top: 1px solid rgba(56, 189, 248, 0.2);
}

.input-container {
    display: flex; background: rgba(2, 6, 23, 0.8); border: 1px solid rgba(56, 189, 248, 0.4);
    border-radius: 50px; padding: 8px 8px 8px 20px; align-items: center; gap: 10px;
}

#chat-input { flex: 1; background: transparent; border: none; color: white; padding: 10px; outline: none; font-size: 14px; }

#send-btn {
    width: 45px; height: 45px; background: #38bdf8; border: none; border-radius: 50%;
    color: #020617; cursor: pointer; transition: 0.3s; display: flex; align-items: center; justify-content: center;
}
#send-btn:hover { background: #fff; transform: rotate(-45deg); }

@keyframes rotateGlow { from { transform: rotate(0deg); } to { transform: rotate(360deg); } }

</style>
</head>
<body>

<canvas id="particleCanvas"></canvas>

<div class="hero">
    <div class="hero-text">
        <p style="color: #38bdf8; font-weight: 700; letter-spacing: 2px; text-transform: uppercase; font-size: 13px;">NEURAL CORE AI v1.0</p>
        <h1>Smart Complaint & Support System</h1>
        <p>Experience crystal clear AI-powered complaint management with real-time tracking.</p>
        <a href="registration.jsp" class="btn">Get Started &rarr;</a>
    </div>
    <div class="hero-img">
        <img src="<%= request.getContextPath() %>/images/mla_dashboard.png" alt="MLA Dashboard">
    </div>
</div>

<section class="info-section">
    <div class="info-img"><img src="<%= request.getContextPath() %>/images/chatbot.png" alt="Citizen Support"></div>
    <div class="info-text">
        <h2>Seamless Citizen Interaction</h2>
        <p>"Our AI chatbot analyzes citizen complaints in real-time to provide instant support and automated solutions."</p>
        <ul style="color: #38bdf8; margin-top: 15px; list-style: square;">
            <li>24/7 Availability</li>
            <li>Multi-language Support</li>
            <li>Automated Ticket Generation</li>
        </ul>
    </div>
</section>

<section class="info-section" style="background: transparent;">
    <div class="info-text">
        <h2>Neural Intelligence Engine</h2>
        <p>"Our system utilizes advanced Natural Language Processing (NLP) to analyze the severity of each complaint."</p>
        <a href="#terminal-section" class="btn" style="background: transparent; border: 1px solid #38bdf8; color: #38bdf8;">Explore AI Tech</a>
    </div>
    <div class="info-img"><img src="<%= request.getContextPath() %>/images/chatbo_hiii.jpg" alt="AI Neural Network"></div>
</section>

<section class="features-section">
    <div class="container">
        <h2 class="section-title">System <span>Features</span></h2>
        <div class="features-grid">
            <div class="feature-card">
                <div class="feature-icon"><i class="fas fa-file-alt"></i></div>
                <h3>Submit Complaints</h3>
                <p>Users can easily submit complaints online with proper documentation and evidence uploading.</p>
            </div>
            <div class="feature-card">
                <div class="feature-icon"><i class="fas fa-map-marker-alt"></i></div>
                <h3>Track Status</h3>
                <p>Monitor your complaint progress in real-time with our advanced tracking system.</p>
            </div>
            <div class="feature-card">
                <div class="feature-icon"><i class="fas fa-robot"></i></div>
                <h3>AI Chatbot</h3>
                <p>Get instant assistance and smart responses using our 24/7 integrated AI chatbot service.</p>
            </div>
        </div>
    </div>
</section>

<div class="terminal" id="terminal-section">
    <div>> Connecting to  Database... [CONNECTED]</div>
    <div>> Fetching Pending Complaints... [12 New Found]</div>
    <div>> AI Severity Analysis: High Priority... [DETECTED]</div>
    <div>> NLP Dashboard Synchronization... [100% SYNC]</div>
    <div>> System Status: [SECURE & ACTIVE]</div>
</div>

<div id="ai-chat-wrapper" style="position: fixed; bottom: 25px; right: 25px; z-index: 10000;">
    
    <div id="chat-toggle-container">
        <div class="outer-glow"></div>
        <button id="chat-toggle-btn">
            </button>
    </div>

    <div id="chat-window">
        <div class="chat-overlay"></div>

        <div class="chat-header">
            <div class="header-status">
                <div class="online-dot"></div>
                <span>NEURAL CORE AI</span>
            </div>
            <i class="fas fa-minus-square" id="close-chat" style="cursor: pointer; color: #38bdf8; font-size: 20px;"></i>
        </div>

        <div id="chat-display">
            <div class="bot-msg">
                🧠 <b>Neural Link Established.</b><br>
                How can I assist you today? You can ask me about the system or provide a Ticket ID.
            </div>
        </div>

        <div class="chat-input-area">
            <div class="input-container">
                <input type="text" id="chat-input" placeholder="Initiate query...">
                <button id="send-btn"><i class="fas fa-paper-plane"></i></button>
            </div>
        </div>
    </div>
</div>

<script>
// Particles (Original logic)
const canvas = document.getElementById('particleCanvas'); 
const ctx = canvas.getContext('2d');
function resize(){ canvas.width = window.innerWidth; canvas.height = window.innerHeight; }
window.addEventListener('resize', resize); resize();
let particles = [];
class Particle {
    constructor(){
        this.x = Math.random() * canvas.width;
        this.y = Math.random() * canvas.height;
        this.size = Math.random() * 2;
        this.speedX = Math.random() * 0.5 - 0.25;
        this.speedY = Math.random() * 0.5 - 0.25;
    }
    update(){
        this.x += this.speedX; this.y += this.speedY;
        if(this.x > canvas.width) this.x = 0; if(this.x < 0) this.x = canvas.width;
        if(this.y > canvas.height) this.y = 0; if(this.y < 0) this.y = canvas.height;
    }
    draw(){
        ctx.fillStyle = 'rgba(56,189,248,0.6)';
        ctx.beginPath(); ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2); ctx.fill();
    }
}
function init(){ for(let i = 0; i < 80; i++){ particles.push(new Particle()); } }
function animate(){
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    particles.forEach(p => { p.update(); p.draw(); });
    requestAnimationFrame(animate);
}
init(); animate();

// Chatbox Logic
const chatWindow = document.getElementById("chat-window");
const toggle = document.getElementById("chat-toggle-container");
const closeBtn = document.getElementById("close-chat");
const sendBtn = document.getElementById("send-btn");
const input = document.getElementById("chat-input");
const display = document.getElementById("chat-display");

toggle.onclick = ()=>{
    chatWindow.style.display = (chatWindow.style.display === "none" || chatWindow.style.display === "") ? "flex" : "none";
}
closeBtn.onclick = ()=>{ chatWindow.style.display = "none"; }

function appendMsg(type, text){
    const div = document.createElement("div");
    div.className = type === "user" ? "user-msg" : "bot-msg";
    div.innerHTML = text;
    display.appendChild(div);
    display.scrollTop = display.scrollHeight;
}

async function sendMsg(){
    let msg = input.value.trim();
    if(!msg) return;
    appendMsg("user", msg);
    input.value="";

    try{
        let res = await fetch('<%= request.getContextPath() %>/AIChatServlet', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'message='+encodeURIComponent(msg)
        });
        let data = await res.text();
        appendMsg("bot", data);
    }catch(e){
        appendMsg("bot","Neural link unstable. Check server connection. ⚠");
    }
}

sendBtn.onclick = sendMsg;
input.addEventListener("keypress", (e) => { if(e.key === "Enter") sendMsg(); });
</script>

<%@ include file="footer.jsp" %>
</body>
</html>