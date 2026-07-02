<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String uri = request.getRequestURI();
    boolean isHomePage = uri.endsWith("home.jsp");
    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
<link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@500;700&family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

<style>

/* --- HEADER FIXED & RESPONSIVE --- */
.nav-wrapper {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    min-height: 70px;
    z-index: 1000;
    background: rgba(3, 7, 18, 0.9); 
    backdrop-filter: blur(15px);
    border-bottom: 1px solid rgba(56, 189, 248, 0.2);

    display: flex;
    justify-content: space-between;
    align-items: center;

    padding: 10px 5%;
    flex-wrap: wrap; /* 🔥 MAIN FIX */
}

/* LOGO */
.logo {
    color: #38bdf8;
    font-family: 'Orbitron', sans-serif;
    font-size: 22px;
    font-weight: 700;
    text-decoration: none;
    white-space: nowrap;
}

.logo span { color: white; }

/* NAV LINKS */
.nav-links {
    display: flex;
    align-items: center;
    flex-wrap: wrap; /* 🔥 FIX */
    justify-content: flex-end;
}

/* LINKS */
.nav-links a {
    color: rgba(255, 255, 255, 0.85);
    text-decoration: none;
    margin: 6px 12px;
    font-size: 12px;
    font-weight: 700;
    position: relative;
    padding: 5px 0;
    transition: 0.3s;
    text-transform: uppercase;
    letter-spacing: 1px;
    white-space: nowrap;
}

/* HOVER EFFECT */
.nav-links a::after {
    content: '';
    position: absolute;
    width: 0;
    height: 2px;
    bottom: 0;
    left: 0;
    background: #38bdf8;
    box-shadow: 0 0 10px #38bdf8;
    transition: 0.3s;
}

.nav-links a:hover {
    color: #38bdf8;
    transform: translateY(-2px);
}

.nav-links a:hover::after {
    width: 100%;
}

/* --- 🟢 USER LOGIN GREEN STYLE --- */
.user-link {
    color: #22c55e !important;
}
.user-link::after {
    background: #22c55e !important;
    box-shadow: 0 0 10px #22c55e !important;
}

/* --- 🔴 ADMIN LOGIN RED STYLE --- */
.admin-link {
    color: #ff6b6b !important;
}
.admin-link::after {
    background: #ff6b6b !important;
    box-shadow: 0 0 10px #ff6b6b !important;
}

/* --- 🟡 DEPT LOGIN AMBER STYLE --- */
.dept-link {
    color: #fbbf24 !important;
}
.dept-link::after {
    background: #fbbf24 !important;
    box-shadow: 0 0 10px #fbbf24 !important;
}

/* 🔥 MOBILE FIX */
@media (max-width: 900px) {
    .nav-wrapper {
        flex-direction: column;
        align-items: flex-start;
    }

    .nav-links {
        width: 100%;
        justify-content: flex-start;
        margin-top: 10px;
    }

    .nav-links a {
        font-size: 11px;
        margin: 5px 10px;
    }
}

</style>
</head>

<body>

<header class="nav-wrapper">
    <a href="<%= ctx %>/home.jsp" class="logo">SmartSupport <span>AI</span></a>
    
    <div class="nav-links">
        <a href="<%= ctx %>/home.jsp">HOME</a>
        
        <% if(isHomePage) { %>
            <a href="<%= ctx %>/analytics.jsp">ANALYTICS</a>
        <% } %>

        <a href="<%= ctx %>/registration.jsp">REGISTRATION</a>
        
        <a href="<%= ctx %>/login.jsp" class="user-link">
            <i class="fas fa-user"></i> USER LOGIN
        </a>
        
        <a href="<%= ctx %>/Department/dept_registration.jsp" class="dept-link">
            <i class="fas fa-building-user"></i> DEPT REGISTRATION
        </a>
       
        <a href="<%= ctx %>/Department/dept_login.jsp" class="dept-link">
            <i class="fas fa-user-lock"></i> DEPT LOGIN
		</a>
       

        <a href="<%= ctx %>/Admin/admin_login.jsp" class="admin-link">
            ADMIN LOGIN
        </a>
    </div>
</header>

</body>
</html>