<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("isAdminLoggedIn") == null) {
        response.sendRedirect("admin_login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Complaints Control Center | Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
            --bg-dark: #020617;
            --card-bg: #0f172a;
            --accent-blue: #38bdf8;
            --accent-green: #22c55e;
            --text-main: #f1f5f9;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
        body { 
            background-color: var(--bg-dark); 
            color: var(--text-main); 
            display: flex; 
            min-height: 100vh; 
            overflow-x: hidden; /* X-axis overflow band kela mule animation mule scroll bar nhi yenar */
            position: relative;
        }

        /* 🔥 १. NEW BACKGROUND IMAGE (Z-INDEX KHAlI) */
        body::before {
            content: "";
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            /* background path - images folder madhe check kar */
            background: 
                linear-gradient(rgba(2, 6, 23, 0.7), rgba(2, 6, 23, 0.8)), /* थोडा डार्क इफेक्ट दिला आहे इमेजवर */
                url('<%= request.getContextPath() %>/images/admin2.jpg') no-repeat center center;
            background-size: cover;
            /* Z-index 3, Animation ani content chya khali thevli ahe mla*/
            z-index: -3;
            opacity: 1;
        }

        /* 🔥 २. RAINBOW GLOW ANIMATION (FAST & CONTINUOUS - Z-INDEX VARTI IMAGE CHYA VARTI) */
        body::after {
            content: "";
            position: fixed;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            /* background size 400% 400% kele ahe */
            background: linear-gradient(
                45deg,
                #38bdf8, /* Blue */
                #22c55e, /* Green */
                #fbbf24, /* Orange */
                #6366f1, /* Indigo */
                #ec4899, /* Pink */
                #38bdf8  /* Blue (back to blue) */
            );
            background-size: 400% 400%;
            /* animation speed 10s kele ahe (Fast) ani continuous thevle ahe */
            animation: floatGlow 10s ease infinite alternate; /* ease thevla mule color switch hताना subtle दिसेल */
            
            /* Z-index -2, Image chya VARTI, pan Content chya khali*/
            z-index: -2;
            opacity: 0.15; /* Glow ThoDa kmi kela mla mule multiple color jast distil ani multiple color jast distil */
        }

        @keyframes floatGlow {
            0% { 
                background-position: 0% 50%;
                transform: translateY(0px) rotate(0deg);
            }
            50% { 
                background-position: 100% 50%;
                transform: translateY(-40px) rotate(2deg);
            }
            100% { 
                background-position: 0% 50%;
                transform: translateY(0px) rotate(0deg);
            }
        }

        /* --- Sidebar --- */
        .sidebar { 
            width: 280px; 
            background: var(--card-bg); 
            border-right: 1px solid rgba(255,255,255,0.1); 
            padding: 30px 20px; 
            position: fixed; 
            height: 100vh; 
            z-index: 100; 
        }
        
        .sidebar h2 { font-family: 'Orbitron', sans-serif; color: var(--accent-blue); font-size: 20px; margin-bottom: 40px; text-align: center; }
        
        .nav-link { 
            color: #94a3b8; 
            text-decoration: none; 
            padding: 15px 20px; 
            border-radius: 12px; 
            margin-bottom: 10px; 
            display: flex; 
            align-items: center; 
            gap: 12px; 
            transition: 0.3s; 
        }
        
        .nav-link:hover, .nav-link.active { background: rgba(56, 189, 248, 0.1); color: var(--accent-blue); }

        /* --- Main Content --- */
        .main-content { 
            flex: 1; 
            margin-left: 280px; 
            padding: 40px; 
            display: flex; 
            flex-direction: column; 
            align-items: center; 
            justify-content: center;
            position: relative; /* content la varti thevnya sathi path added */
            z-index: 1; /* content animation chya varti thevli path added */
        }
        
        .menu-title { 
            font-family: 'Orbitron', sans-serif; 
            font-size: 30px; 
            color: var(--accent-blue); 
            margin-bottom: 60px; 
            text-align: center; 
            letter-spacing: 4px;
            text-transform: uppercase;
        }

        /* --- कार्ड्स डिझाईन (UNCHANGED) --- */
        .menu-grid { 
            display: grid; 
            grid-template-columns: repeat(3, 1fr); 
            gap: 30px; 
            width: 100%; 
            max-width: 1100px; 
        }

        .menu-card {
            background: rgba(15, 23, 42, 0.8);
            padding: 50px 30px;
            border-radius: 20px;
            text-align: center;
            border: 1px solid rgba(255, 255, 255, 0.05);
            text-decoration: none;
            color: white;
            transition: all 0.4s ease;
            position: relative;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
        }

        /* Hover Effects */
        .menu-card:hover {
            transform: translateY(-10px);
            background: rgba(30, 41, 59, 0.9);
            border-color: var(--accent-blue);
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.5), 0 0 15px rgba(56, 189, 248, 0.2);
        }

        /* Icons Styling - No Circles, Just Sharp */
        .menu-card i { 
            font-size: 55px; 
            color: var(--accent-blue); 
            margin-bottom: 25px;
            filter: drop-shadow(0 0 8px rgba(56, 189, 248, 0.4));
            transition: 0.3s;
        }

        .menu-card:hover i {
            transform: scale(1.1);
            color: #fff;
            filter: drop-shadow(0 0 15px var(--accent-blue));
        }

        .menu-card h3 { 
            font-size: 20px; 
            font-weight: 800; 
            margin-bottom: 15px; 
            font-family: 'Orbitron', sans-serif; 
            letter-spacing: 1px;
            color: #fff;
        }

        .menu-card p { 
            font-size: 14px; 
            color: #94a3b8; 
            line-height: 1.6;
        }

        /* Bottom Glow Line */
        .card-line {
            position: absolute;
            bottom: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 0;
            height: 3px;
            background: var(--accent-blue);
            transition: 0.4s;
        }

        .menu-card:hover .card-line {
            width: 80%;
            box-shadow: 0 0 10px var(--accent-blue);
        }

    </style>
</head>
<body>

    <aside class="sidebar">
        <h2>SMART_ADMIN</h2>
        <a href="admin_dashboard.jsp" class="nav-link"><i class="fas fa-th-large"></i> Dashboard</a>
        <a href="complaints_menu.jsp" class="nav-link active"><i class="fas fa-clipboard-list"></i> Complaints</a>
        <a href="view_feedback.jsp" class="nav-link"><i class="fas fa-star"></i> Feedbacks</a>
        <a href="logout.jsp" class="nav-link" style="margin-top: auto; color: #ef4444;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

    <main class="main-content">
        <h1 class="menu-title">Complaints Center</h1>
        
        <div class="menu-grid">
            <a href="view_complaints.jsp" class="menu-card">
                <i class="fas fa-folder-open"></i>
                <h3>View All</h3>
                <p>Access and monitor the complete database of registered complaints.</p>
                <div class="card-line"></div>
            </a>

            <a href="assign_complaints.jsp" class="menu-card">
                <i class="fas fa-user-check"></i>
                <h3>Assign Case</h3>
                <p>Allocate pending grievances to the respective departments.</p>
                <div class="card-line"></div>
            </a>

            <a href="resolved_complaints.jsp" class="menu-card">
                <i class="fas fa-history"></i>
                <h3>Resolved Log</h3>
                <p>View the history of all successfully resolved complaints.</p>
                <div class="card-line"></div>
            </a>
        </div>
    </main>

</body>
</html>