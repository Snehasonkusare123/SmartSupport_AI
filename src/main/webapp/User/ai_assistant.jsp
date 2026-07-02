<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="user_header.jsp" %>

<%
    String userName = (String) session.getAttribute("userName");
    if (session.getAttribute("userEmail") == null) {
        response.sendRedirect(request.getContextPath() + "/Front/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>AI Assistant | SmartSupport</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@600&family=Plus+Jakarta+Sans:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
        body { 
            background: #020617; 
            color: white; 
            height: 100vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            position: relative;
        }

        /* --- 🔥 AI STYLE BACKGROUND ANIMATION (Unique Spheres) --- */
        #ai-bg-canvas {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            z-index: -1;
            pointer-events: none;
        }

        body::before {
            content: "";
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: url('<%= request.getContextPath() %>/images/user_backgra.jpg') no-repeat center center;
            background-size: cover;
            opacity: 0.15;
            z-index: -2;
        }

        .chat-wrapper {
            flex: 1;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
            z-index: 10;
        }

        .chat-container {
            width: 100%;
            max-width: 900px;
            height: 85vh;
            background: rgba(15, 23, 42, 0.8);
            border: 1px solid rgba(56, 189, 248, 0.2);
            border-radius: 30px;
            backdrop-filter: blur(20px);
            display: flex;
            flex-direction: column;
            box-shadow: 0 25px 50px rgba(0,0,0,0.5);
            overflow: hidden;
        }

        /* --- 🔥 NEW BANNER IMAGE PLACEMENT --- */
        .chat-banner {
            width: 100%;
            height: 400px; /* Banner height */
            background: url('<%= request.getContextPath() %>/images/comp_chat.jpg') no-repeat center center;
           
            background-position: center top;
            border-bottom: 2px solid rgba(56, 189, 248, 0.3);
            filter: brightness(0.9);
            margin-top: -160px;
            border-radius: 50px 50px 0 0;
        }

        .chat-header {
            padding: 15px 30px;
            background: rgba(56, 189, 248, 0.1);
            border-bottom: 1px solid rgba(56, 189, 248, 0.2);
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .bot-status {
            width: 12px; height: 12px;
            background: #22c55e;
            border-radius: 50%;
            box-shadow: 0 0 10px #22c55e;
            animation: pulse 2s infinite;
        }

        @keyframes pulse { 0% { opacity: 0.5; } 50% { opacity: 1; } 100% { opacity: 0.5; } }

        .chat-header h3 { font-family: 'Orbitron', sans-serif; font-size: 18px; color: #38bdf8; }

        #chat-messages {
            flex: 1;
            padding: 30px;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
            gap: 20px;
            scrollbar-width: thin;
            scrollbar-color: #38bdf8 transparent;
        }

        .message {
            max-width: 75%;
            padding: 15px 20px;
            border-radius: 20px;
            font-size: 14px;
            line-height: 1.6;
            position: relative;
            animation: messageFade 0.4s ease;
        }

        @keyframes messageFade { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }

        .bot-message {
            align-self: flex-start;
            background: rgba(30, 41, 59, 0.8);
            color: #f1f5f9;
            border-bottom-left-radius: 5px;
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .user-message {
            align-self: flex-end;
            background: linear-gradient(135deg, #38bdf8, #2563eb);
            color: white;
            border-bottom-right-radius: 5px;
            box-shadow: 0 10px 20px rgba(37, 99, 235, 0.2);
        }

        .chat-input-area {
            padding: 25px 30px;
            background: rgba(2, 6, 23, 0.5);
            display: flex;
            gap: 15px;
        }

        .chat-input-area input {
            flex: 1;
            background: rgba(15, 23, 42, 0.9);
            border: 1px solid rgba(56, 189, 248, 0.3);
            border-radius: 15px;
            padding: 15px 25px;
            color: white;
            outline: none;
        }

        .send-btn {
            background: #38bdf8;
            color: #020617;
            border: none;
            width: 50px; height: 50px;
            border-radius: 15px;
            cursor: pointer;
            transition: 0.3s;
            display: flex;
            justify-content: center;
            align-items: center;
            font-size: 18px;
        }

        .send-btn:hover { transform: scale(1.1); box-shadow: 0 0 20px #38bdf8; }
    </style>
</head>
<body>

<canvas id="ai-bg-canvas"></canvas>

<div class="chat-wrapper">
    <div class="chat-container">
        <div class="chat-banner"></div>

        <div class="chat-header">
            <div class="bot-status"></div>
            <div>
                <h3>SmartSupport AI Bot</h3>
                <p style="font-size: 11px; color: #94a3b8;">Online | Powered by NLP</p>
            </div>
        </div>

        <div id="chat-messages">
            <div class="message bot-message">
                Hello <strong><%= userName %></strong>! 👋 I am your SmartSupport AI. How can I help you navigate the system today?
            </div>
        </div>

        <div class="chat-input-area">
            <input type="text" id="user-input" placeholder="Type your message here..." onkeypress="handleEnter(event)">
            <button class="send-btn" onclick="sendMessage()">
                <i class="fas fa-paper-plane"></i>
            </button>
        </div>
    </div>
</div>

<script>
    // --- 🔥 AI BACKGROUND ANIMATION SCRIPT ---
    const canvas = document.getElementById('ai-bg-canvas');
    const ctx = canvas.getContext('2d');
    let spheres = [];

    function resize() {
        canvas.width = window.innerWidth;
        canvas.height = window.innerHeight;
    }
    window.addEventListener('resize', resize);
    resize();

    class Sphere {
        constructor() {
            this.x = Math.random() * canvas.width;
            this.y = Math.random() * canvas.height;
            this.r = Math.random() * 4 + 1;
            this.dx = (Math.random() - 0.5) * 0.8;
            this.dy = (Math.random() - 0.5) * 0.8;
        }
        draw() {
            ctx.beginPath();
            ctx.arc(this.x, this.y, this.r, 0, Math.PI * 2);
            ctx.fillStyle = "rgba(56, 189, 248, 0.4)";
            ctx.shadowBlur = 10;
            ctx.shadowColor = "#38bdf8";
            ctx.fill();
        }
        update() {
            if (this.x > canvas.width || this.x < 0) this.dx = -this.dx;
            if (this.y > canvas.height || this.y < 0) this.dy = -this.dy;
            this.x += this.dx;
            this.y += this.dy;
            this.draw();
        }
    }

    function initBg() {
        for (let i = 0; i < 50; i++) spheres.push(new Sphere());
    }

    function animateBg() {
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        spheres.forEach(s => s.update());
        requestAnimationFrame(animateBg);
    }
    initBg(); animateBg();

    // --- CHAT LOGIC ---
    const chatMessages = document.getElementById('chat-messages');
    const userInput = document.getElementById('user-input');

    function handleEnter(e) { if (e.key === 'Enter') sendMessage(); }

    function sendMessage() {
        const message = userInput.value.trim();
        if (message === "") return;
        appendMessage(message, 'user-message');
        userInput.value = "";
        setTimeout(() => {
            const botResponse = getBotResponse(message);
            appendMessage(botResponse, 'bot-message');
        }, 800);
    }

    function appendMessage(text, className) {
        const msgDiv = document.createElement('div');
        msgDiv.className = `message ${className}`;
        msgDiv.innerHTML = text;
        chatMessages.appendChild(msgDiv);
        chatMessages.scrollTop = chatMessages.scrollHeight;
    }

    function getBotResponse(input) {
        const query = input.toLowerCase();
        
        
        const hours = new Date().getHours();
        let timeGreet = "Hello";
        if (hours < 12) timeGreet = "Good Morning";
        else if (hours < 17) timeGreet = "Good Afternoon";
        else timeGreet = "Good Evening";

        if (query.includes("hello") || query.includes("hi") || query.includes("hey")) {
            return timeGreet + " <strong><%= userName %></strong>! 👋 I am your SmartSupport AI. How can I assist you with your grievances today?";
        } 
       
      
        else if (query.includes("log") || query.includes("register") || query.includes("file") || query.includes("complaint")) {
            return "To log a complaint: <br>1. Go to the <strong>Log Complaint</strong> section.<br>2. Select the Department (e.g., Municipal, Police).<br>3. Describe your issue and upload photos/audio if needed.";
        }
        
        else if (query.includes("track") || query.includes("status") || query.includes("check my complaint")) {
            return "You can check the progress of your grievances in the <strong>Live Tracking</strong> section. It shows real-time updates: 'Pending' or 'Solved'.";
        }

       
        else if (query.includes("feedback") || query.includes("suggest") || query.includes("rate")) {
            return "We value your opinion! Please visit the <strong>Feedback</strong> section to rate our system and share your suggestions.";
        }

        
        else if (query.includes("contact") || query.includes("helpdesk") || query.includes("support")) {
            return "You can reach our main support desk at <strong>support@complaint.com</strong> or call our helpline at +91 98765 43210.";
        }
        else if (query.includes("location") || query.includes("office") || query.includes("where")) {
            return "Our central administrative office is located in <strong>Amravati, Maharashtra</strong>. However, this portal is accessible 24/7 from anywhere!";
        }

      
        else if (query.includes("municipal") || query.includes("garbage") || query.includes("road")) {
            return "For issues like garbage, street lights, or road maintenance, select <strong>Municipal</strong> domain.";
        }
        else if (query.includes("electricity") || query.includes("mseb") || query.includes("light") || query.includes("power")) {
            return "Power outages or billing issues? Choose <strong>MSEB (Electricity)</strong> department.";
        }
        else if (query.includes("police") || query.includes("cyber") || query.includes("safety")) {
            return "For cyber fraud or local security issues, use our <strong>Police</strong> department module.";
        }

        
        else if (query.includes("bus") || query.includes("st") || query.includes("transport")) {
            return "For public transport or ST bus related complaints, select the <strong>Transport</strong> department.";
        }
        else if (query.includes("hospital") || query.includes("health") || query.includes("doctor")) {
            return "Medical or Public Health issues? Please use the <strong>Public Health</strong> module in the complaint form.";
        }

        else if (query.includes("who are you") || query.includes("how you work") || query.includes("what is this")) {
            return "I am an AI-powered portal designed to bridge the gap between citizens and authorities quickly.";
        }

        else if (query.includes("thank") || query.includes("ok") || query.includes("fine") || query.includes("thanks")) {
            return "You're welcome! 😊 I'm always here to help. Anything else?";
        }
        else if (query.includes("bye") || query.includes("goodbye")) {
            return "Goodbye! Have a productive day ahead. Stay safe!";
        }

        
        else {
            return "I understood you are asking about '" + input + "'. To assist you better, please ask about 'how to log a complaint', 'track status', or mention a department like 'Municipal', 'MSEB', or 'Police'.";
        }
    }
</script>

</body>
</html>