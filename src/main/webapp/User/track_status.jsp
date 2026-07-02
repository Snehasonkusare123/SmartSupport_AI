<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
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
    <title>Track Status | SmartSupport AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@600&family=Plus+Jakarta+Sans:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.4/css/lightbox.min.css">
    
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        body { background: #020617; color: white; min-height: 100vh; overflow-x: hidden; position: relative; }
        
        body::after {
            content: ""; position: fixed; top: -50%; left: -50%; width: 200%; height: 200%;
            background: linear-gradient(45deg, #38bdf8, #22c55e, #fbbf24, #6366f1, #ec4899, #38bdf8);
            background-size: 400% 400%; animation: floatGlow 10s ease infinite alternate;
            z-index: -2; opacity: 0.15; 
        }

        @keyframes floatGlow {
            0% { background-position: 0% 50%; transform: translateY(0px) rotate(0deg); }
            50% { background-position: 100% 50%; transform: translateY(-40px) rotate(2deg); }
            100% { background-position: 0% 50%; transform: translateY(0px) rotate(0deg); }
        }

        .container { max-width: 1250px; margin: 50px auto; padding: 20px; position: relative; z-index: 1; }
        .back-nav { margin-bottom: 20px; }
        .btn-back { color: #38bdf8; text-decoration: none; font-size: 14px; font-weight: bold; cursor: pointer; }
        .btn-back:hover { color: white; }
        
        h2 { font-family: 'Orbitron', sans-serif; color: #38bdf8; margin-bottom: 30px; letter-spacing: 2px; }
        h2 span { color: white; }

        .status-table { width: 100%; border-collapse: separate; border-spacing: 0 15px; margin-top: 20px; }
        .status-table th { padding: 15px; text-align: left; color: #94a3b8; font-size: 11px; text-transform: uppercase; border-bottom: 1px solid rgba(56, 189, 248, 0.1); }
        
        .status-row { background: rgba(15, 23, 42, 0.8); backdrop-filter: blur(10px); border: 1px solid rgba(56, 189, 248, 0.2); transition: 0.3s; }
        .status-row td { padding: 20px; font-size: 13px; vertical-align: middle; }

        .badge { padding: 5px 12px; border-radius: 20px; font-size: 10px; font-weight: 800; text-transform: uppercase; min-width: 100px; text-align: center; display: inline-block; }
        .pending { background: rgba(245, 158, 11, 0.1); color: #f59e0b; border: 1px solid #f59e0b; }
        .in-progress { background: rgba(56, 189, 248, 0.1); color: #38bdf8; border: 1px solid #38bdf8; }
        .solved { background: rgba(34, 197, 94, 0.1); color: #22c55e; border: 1px solid #22c55e; }

        .media-btn { color: #38bdf8; text-decoration: none; font-size: 18px; transition: 0.3s; cursor: pointer; }
        .media-btn:hover { color: white; transform: translateY(-2px); }
        .no-media { color: rgba(255, 255, 255, 0.1); }

        .work-proof-img { width: 45px; height: 35px; border-radius: 4px; object-fit: cover; border: 1px solid var(--solved); cursor: pointer; border: 1px solid #22c55e; }
        
        /* Clickable Resolution Styles */
        .res-desc { font-size: 11px; color: #cbd5e1; max-width: 180px; font-style: italic; }
        .clickable-message {
            max-width: 180px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            cursor: pointer;
            transition: 0.2s;
            padding: 6px;
            border-radius: 6px;
        }
        .clickable-message:hover {
            color: #38bdf8;
            background: rgba(56, 189, 248, 0.08);
        }

        /* 🧠 --- ULTRA FUTURISTIC CYBER POPUP MODAL --- */
        .modal-overlay {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(2, 6, 23, 0.85); backdrop-filter: blur(10px);
            display: none; align-items: center; justify-content: center; z-index: 10000;
            opacity: 0; transition: opacity 0.3s ease;
        }
        .modal-box {
            background: radial-gradient(circle at top left, #0f172a, #020617);
            border: 2px solid rgba(56, 189, 248, 0.4); width: 600px; max-width: 90%;
            border-radius: 24px; padding: 35px; position: relative;
            box-shadow: 0 0 50px rgba(56, 189, 248, 0.2);
            transform: scale(0.8); transition: transform 0.3s ease;
        }
        .modal-overlay.active { display: flex; opacity: 1; }
        .modal-overlay.active .modal-box { transform: scale(1); }

        .modal-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid rgba(56, 189, 248, 0.2); padding-bottom: 15px; margin-bottom: 20px; }
        .modal-header h3 { font-family: 'Orbitron', sans-serif; color: #38bdf8; font-size: 15px; letter-spacing: 1px; }
        .close-modal { color: #64748b; cursor: pointer; font-size: 20px; transition: 0.3s; }
        .close-modal:hover { color: #ef4444; }

        .modal-body { color: #e2e8f0; font-size: 14.5px; line-height: 1.8; white-space: pre-wrap; background: rgba(2, 6, 23, 0.5); padding: 20px; border-radius: 12px; border: 1px solid rgba(255,255,255,0.03); max-height: 300px; overflow-y: auto; }
        .modal-body::-webkit-scrollbar { width: 4px; }
        .modal-body::-webkit-scrollbar-thumb { background: #38bdf8; border-radius: 10px; }
        
        .modal-footer { margin-top: 20px; text-align: right; font-size: 11px; color: #64748b; font-family: 'Orbitron', sans-serif; }
    </style>
</head>
<body>

<div class="container">
    <div class="back-nav">
        <a href="user_home.jsp" class="btn-back"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
    </div>
    
    <h2><i class="fas fa-tasks"></i> COMPLAINT <span>TRACKER</span></h2>
    
    <table class="status-table">
        <thead>
            <tr>
                <th>ID</th>
                <th>Dept</th>
                <th>Issue</th>
                <th>User Media (Photos & Audio)</th>
                <th>Dept Resolution</th>
                <th>Work Proof</th>
                <th>Date</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>
            <%
                Connection con = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
                    String sql = "SELECT * FROM complaints WHERE user_email = ? ORDER BY created_at DESC";
                    PreparedStatement ps = con.prepareStatement(sql);
                    ps.setString(1, userEmail);
                    ResultSet rs = ps.executeQuery();

                    while(rs.next()) {
                        int compId = rs.getInt("id");
                        String status = rs.getString("status");
                        String statusClass = "pending";
                        if(status.equalsIgnoreCase("Solved")) statusClass = "solved";
                        else if(status.equalsIgnoreCase("In-Progress")) statusClass = "in-progress";

                        String p1 = rs.getString("photo_path1");
                        String p2 = rs.getString("photo_path2");
                        String p3 = rs.getString("photo_path3");
                        String audio = rs.getString("audio_path");
                        
                        String resDesc = rs.getString("resolution_desc");
                        String resPhoto = rs.getString("resolution_photo");
                        String deptName = rs.getString("department") != null ? rs.getString("department") : "Department";
                        
                        // 🔥 [FIXED LOGIC]: जाव्हास्क्रिप्ट क्रॅश होऊ नये म्हणून आपण स्ट्रिंगमधील कोट्स आणि नवीन ओळी (Enter) पूर्णपणे सुरक्षित क्लीन करून घेत आहोत
                        String safeResDesc = "";
                        if (resDesc != null) {
                            safeResDesc = resDesc.replace("\\", "\\\\")
                                                 .replace("'", "\\'")
                                                 .replace("\"", "\\\"")
                                                 .replace("\r", "")
                                                 .replace("\n", "\\n");
                        }
            %>
            <tr class="status-row">
                <td style="color: #38bdf8; font-weight: bold;">#<%= compId %></td>
                <td style="font-size: 11px;"><%= deptName %></td>
                <td><%= rs.getString("category") %></td>
                
                <td>
                    <% if(p1 != null && !p1.equals("default.png") && !p1.isEmpty()) { %>
                        <a href="<%= request.getContextPath() %>/image?name=<%= p1 %>" data-lightbox="user-<%= compId %>" class="media-btn" title="View Photo 1">
                            <i class="fas fa-image"></i>
                        </a>
                    <% } %>
                    
                    <% if(p2 != null && !p2.equals("default.png") && !p2.isEmpty()) { %>
                        <a href="<%= request.getContextPath() %>/image?name=<%= p2 %>" data-lightbox="user-<%= compId %>" class="media-btn" style="margin-left:5px;" title="View Photo 2">
                            <i class="fas fa-image"></i>
                        </a>
                    <% } %>
                    
                    <% if(p3 != null && !p3.equals("default.png") && !p3.isEmpty()) { %>
                        <a href="<%= request.getContextPath() %>/image?name=<%= p3 %>" data-lightbox="user-<%= compId %>" class="media-btn" style="margin-left:5px;" title="View Photo 3">
                            <i class="fas fa-image"></i>
                        </a>
                    <% } %>

                    <% if(audio != null && !audio.equals("none.mp3") && !audio.isEmpty()) { %>
                        <a href="<%= request.getContextPath() %>/uploads/<%= audio %>" target="_blank" class="media-btn" style="margin-left:12px;" title="Play Audio">
                            <i class="fas fa-volume-up"></i>
                        </a>
                    <% } %>
                    
                    <% if((p1==null || p1.equals("default.png")) && (audio==null || audio.equals("none.mp3"))) { %>
                        <span class="no-media">No Media</span>
                    <% } %>
                </td>

                <td>
                    <div class="res-desc">
                        <% if(resDesc != null && !resDesc.isEmpty()) { %>
                            <div class="clickable-message" onclick="openResolutionModal('<%= compId %>', '<%= deptName %>', '<%= safeResDesc %>')" title="Click to read full log">
                                <%= resDesc %>
                            </div>
                        <% } else { %>
                            <span style='opacity:0.3;'>Awaiting resolution...</span>
                        <% } %>
                    </div>
                </td>

                <td>
                    <% if(resPhoto != null && !resPhoto.equals("no_image.png") && !resPhoto.isEmpty()) { %>
                        <a href="<%= request.getContextPath() %>/uploads/<%= resPhoto %>" data-lightbox="res-<%= compId %>">
                            <img src="<%= request.getContextPath() %>/uploads/<%= resPhoto %>" class="work-proof-img" title="View Dept Proof">
                        </a>
                    <% } else { %>
                        <i class="fas fa-camera no-media" title="No Proof Uploaded"></i>
                    <% } %>
                </td>

                <td style="color: #64748b; font-size: 11px;"><%= rs.getTimestamp("created_at") %></td>
                <td><span class="badge <%= statusClass %>"><%= status %></span></td>
            </tr>
            <% } } catch(Exception e) { out.println("<tr><td colspan='8'>Error: " + e.getMessage() + "</td></tr>"); } finally { if(con != null) con.close(); } %>
        </tbody>
    </table>
</div>

<div class="modal-overlay" id="resolutionModal">
    <div class="modal-box">
        <div class="modal-header">
            <h3 id="modalTitle">NEURAL RESOLUTION LOG</h3>
            <i class="fas fa-times close-modal" onclick="closeResolutionModal()"></i>
        </div>
        <div class="modal-body" id="modalMessage">
            </div>
        <div class="modal-footer">
            <i class="fas fa-microchip"></i> Verified By SmartSupport Neural Engine
        </div>
    </div>
</div>

<%@ include file="../Front/footer.jsp" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.4/js/lightbox.min.js"></script>
<script>
    lightbox.option({ 'resizeDuration': 200, 'wrapAround': true, 'albumLabel': "Image %1 of %2" });
    
    function showNoMediaAlert(type) {
        Swal.fire({ title: 'Not Found', text: 'No ' + type.toLowerCase() + ' evidence.', icon: 'info', background: '#0f172a', color: '#fff', confirmButtonColor: '#38bdf8' });
    }

    // 🔥 DYNAMIC MODAL FUNCTIONS (पॉपअप उघडणे आणि बंद करण्याचे कडक लॉजिक)
    function openResolutionModal(ticketId, deptName, fullMessage) {
        const modal = document.getElementById("resolutionModal");
        document.getElementById("modalTitle").innerHTML = "CASE #" + ticketId + " | " + deptName.toUpperCase() + " LOG";
        
        // इथल्या जाव्हास्क्रिप्टच्या स्पेशल न्यू-लाईन कॅरेक्टर (\n) ला नीट टेक्स्टमध्ये बदलण्यासाठी
        let formattedMessage = fullMessage.replace(/\\n/g, '\n');
        document.getElementById("modalMessage").innerText = formattedMessage;
        
        modal.style.display = "flex";
        setTimeout(() => {
            modal.classList.add("active");
        }, 10);
    }

    function closeResolutionModal() {
        const modal = document.getElementById("resolutionModal");
        modal.classList.remove("active");
        setTimeout(() => {
            modal.style.display = "none";
        }, 300);
    }

    // पॉपअपच्या बाहेर रिकाम्या जागेवर क्लिक केल्यास बंद करणे
    window.onclick = function(event) {
        const modal = document.getElementById("resolutionModal");
        if (event.target === modal) {
            closeResolutionModal();
        }
    }
</script>
</body>
</html>