<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="user_header.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Feedback | SmartSupport AI</title>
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
        }

        /* --- 🔥 Moving Background Gradient --- */
        body::before {
            content: "";
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: radial-gradient(circle at 50% 50%, rgba(56, 189, 248, 0.05), transparent 80%);
            z-index: -1;
        }

        .feedback-container {
            max-width: 650px;
            margin: 80px auto;
            padding: 50px;
            background: rgba(15, 23, 42, 0.9);
            border: 1px solid rgba(56, 189, 248, 0.3);
            border-radius: 40px;
            backdrop-filter: blur(25px);
            text-align: center;
            box-shadow: 0 0 50px rgba(56, 189, 248, 0.15);
            animation: fadeInDown 0.8s ease-out;
            position: relative;
        }

        /* Decorative Glow */
        .feedback-container::after {
            content: ''; position: absolute; top: -2px; left: -2px; right: -2px; bottom: -2px;
            background: linear-gradient(45deg, #38bdf8, transparent, #2563eb);
            z-index: -1; border-radius: 42px; opacity: 0.3;
        }

        h2 { font-family: 'Orbitron', sans-serif; color: #38bdf8; margin-bottom: 10px; letter-spacing: 3px; text-transform: uppercase; }
        .sub-text { color: #94a3b8; margin-bottom: 40px; font-size: 15px; }

        /* --- ⭐ Animated Star Rating --- */
        .star-rating {
            display: flex; justify-content: center; flex-direction: row-reverse;
            gap: 15px; margin-bottom: 40px;
        }

        .star-rating input { display: none; }

        .star-rating label {
            font-size: 45px; color: rgba(255, 255, 255, 0.1);
            cursor: pointer; transition: 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        .star-rating label:hover,
        .star-rating label:hover ~ label,
        .star-rating input:checked ~ label {
            color: #fbbf24; /* Golden Yellow */
            text-shadow: 0 0 20px rgba(251, 191, 36, 0.6);
            transform: scale(1.2);
        }

        .form-group { margin-bottom: 25px; text-align: left; }
        label.field-label { display: block; margin-bottom: 10px; color: #38bdf8; font-size: 12px; font-family: 'Orbitron', sans-serif; }

        textarea {
            width: 100%; padding: 20px; background: rgba(2, 6, 23, 0.8);
            border: 1px solid rgba(56, 189, 248, 0.2); border-radius: 20px;
            color: white; font-size: 15px; outline: none; resize: none; transition: 0.3s;
        }

        textarea:focus { border-color: #38bdf8; box-shadow: 0 0 20px rgba(56, 189, 248, 0.2); }

        .submit-feedback {
            width: 100%; padding: 20px;
            background: linear-gradient(135deg, #38bdf8 0%, #2563eb 100%);
            border: none; border-radius: 20px; color: white;
            font-family: 'Orbitron', sans-serif; font-weight: 900; font-size: 16px;
            cursor: pointer; transition: 0.5s; letter-spacing: 2px;
        }

        .submit-feedback:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 30px rgba(37, 99, 235, 0.4);
            filter: brightness(1.2);
        }
    </style>
</head>
<body>

<div class="feedback-container">
    <h2>System Feedback</h2>
    <p class="sub-text">Your insights help our AI grow stronger.</p>

   <form action="<%= request.getContextPath() %>/User/SubmitFeedbackServlet" method="post">
        <div class="star-rating">
            <input type="radio" id="star5" name="rating" value="5" required/><label for="star5" class="fas fa-star"></label>
            <input type="radio" id="star4" name="rating" value="4"/><label for="star4" class="fas fa-star"></label>
            <input type="radio" id="star3" name="rating" value="3"/><label for="star3" class="fas fa-star"></label>
            <input type="radio" id="star2" name="rating" value="2"/><label for="star2" class="fas fa-star"></label>
            <input type="radio" id="star1" name="rating" value="1"/><label for="star1" class="fas fa-star"></label>
        </div>

        <div class="form-group">
            <label class="field-label">Detailed Suggestions</label>
            <textarea name="comment" rows="4" placeholder="How was your experience with SmartSupport AI?" required></textarea>
        </div>

        <button type="submit" class="submit-feedback">TRANSMIT FEEDBACK <i class="fas fa-paper-plane"></i></button>
    </form>
</div>

<script>
    // ✅ URLParams vaprun success popup trigger kela ahe
    const urlParams = new URLSearchParams(window.location.search);
    if (urlParams.get('status') === 'success') {
        Swal.fire({
            title: '<span style="font-family:Orbitron; color:#38bdf8;">THANK YOU!</span>',
            html: '<p style="color:#cbd5e1;">Your feedback has been successfully processed. We appreciate your contribution to SmartSupport AI.</p>',
            icon: 'success',
            background: '#0f172a',
            confirmButtonColor: '#38bdf8',
            showClass: { popup: 'animate__animated animate__zoomIn' }
        }).then(() => {
            window.location.href = 'user_home.jsp'; // ✅ Ok dablyavar dashboard var jail
        });
    }
</script>

<div style="margin-top: 50px;">
    <%@ include file="../Front/footer.jsp" %>
</div>

</body>
</html>