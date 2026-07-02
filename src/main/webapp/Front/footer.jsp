<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<footer class="main-footer">
    <div class="footer-container">
        <div class="footer-box">
            <h3>About <span>System</span></h3>
            <p>Smart Complaint & Support System helps users submit complaints, track progress, and receive AI-based support instantly.</p>
            <div class="social-icons">
                <a href="#"><i class="fab fa-facebook-f"></i></a>
                <a href="#"><i class="fab fa-twitter"></i></a>
                <a href="#"><i class="fab fa-instagram"></i></a>
                <a href="#"><i class="fab fa-linkedin-in"></i></a>
            </div>
        </div>

        <div class="footer-box centered-links">
            <h3>Quick <span>Links</span></h3>
            <ul>
                <li><a href="<%= request.getContextPath() %>/home.jsp"><i class="fas fa-home"></i> Home</a></li>
                <li><a href="<%= request.getContextPath() %>/registration.jsp"><i class="fas fa-user-plus"></i> Registration</a></li>
                <li><a href="<%= request.getContextPath() %>/login.jsp"><i class="fas fa-sign-in-alt"></i> User Login</a></li>
            </ul>
        </div>

        <div class="footer-box">
            <h3>Contact <span>Us</span></h3>
            <div class="contact-item">
                <i class="fas fa-envelope"></i> <p>support@complaint.com </p>
            </div>
            <div class="contact-item">
                <i class="fas fa-phone-alt"></i> <p>+91 98765 43210 </p>
            </div>
            <div class="contact-item">
                <i class="fas fa-map-marker-alt"></i> <p>Amravati, Maharashtra, India</p>
            </div>
        </div>
    </div>

    <div class="footer-bottom">
        <p>&copy; 2026 <span>Smart Complaint System</span> | All Rights Reserved </p>
    </div>
</footer>

<style>
    .main-footer {
        background: #030712;
        padding: 20px 10% 10px; /* 🔻 reduced padding */
        border-top: 1px solid rgba(56, 189, 248, 0.15);
        position: relative;
        z-index: 30;
        width: 100%;
        clear: both;
    }

    .footer-container {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 20px; /* 🔻 reduced gap */
        margin-bottom: 15px;
    }

    .centered-links {
        text-align: center;
    }

    .centered-links ul {
        padding: 0;
        list-style: none;
        display: inline-block;
        text-align: left;
    }

    .footer-box h3 {
        font-family: 'Orbitron', sans-serif;
        font-weight: 700;
        color: white;
        font-size: 14px; /* 🔻 smaller */
        margin-bottom: 10px;
        text-transform: uppercase;
        letter-spacing: 1px;
    }

    .footer-box h3 span { color: #38bdf8; }

    .footer-box p, 
    .footer-box ul li a { 
        color: #94a3b8; 
        font-size: 13px; /* 🔻 smaller */
        line-height: 1.4; 
        text-decoration: none;
        transition: 0.3s ease;
    }

    .footer-box ul li {
        margin-bottom: 6px; /* 🔻 reduced */
    }

    .footer-box ul li a i {
        color: #38bdf8;
        margin-right: 8px;
        font-size: 12px;
        width: 16px;
        text-align: center;
    }

    .footer-box ul li a:hover { 
        color: #38bdf8; 
        padding-left: 4px; 
    }

    .contact-item { 
        display: flex; 
        align-items: center; 
        margin-bottom: 6px; /* 🔻 reduced */
        gap: 8px; 
    }

    .contact-item i { color: #38bdf8; font-size: 13px; }

    .social-icons { display: flex; gap: 10px; margin-top: 10px; }
    
    .social-icons a {
        width: 26px; height: 26px; /* 🔻 smaller */
        background: rgba(56, 189, 248, 0.05);
        border: 1px solid rgba(56, 189, 248, 0.2); 
        color: #38bdf8;
        display: flex; justify-content: center; align-items: center;
        border-radius: 50%; font-size: 12px;
        text-decoration: none; transition: 0.4s;
    }

    .social-icons a:hover {
        background: #38bdf8; color: #030712;
        box-shadow: 0 0 10px #38bdf8; transform: translateY(-2px);
    }

    .footer-bottom {
        text-align: center; 
        padding-top: 10px; /* 🔻 reduced */
        border-top: 1px solid rgba(255, 255, 255, 0.05);
        font-size: 11px; /* 🔻 smaller */
        color: #64748b;
    }

    .footer-bottom span { color: #38bdf8; font-weight: 600; }
</style>