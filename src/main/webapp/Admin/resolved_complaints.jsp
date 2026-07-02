<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
    // सेशन चेक - अ‍ॅडमिन लॉगइन आहे का ते पाहणे
    if (session.getAttribute("isAdminLoggedIn") == null) {
        response.sendRedirect("admin_login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Resolved History | Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&family=Orbitron:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.4/css/lightbox.min.css">
    
    <style>
        :root { --bg-dark: #020617; --card-bg: #0f172a; --accent-blue: #38bdf8; --accent-green: #22c55e; --text-main: #f1f5f9; }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        
        body { background-color: var(--bg-dark); color: var(--text-main); display: flex; min-height: 100vh; overflow-x: hidden; position: relative; }
        
        body::after {
            content: ""; position: fixed; top: -50%; left: -50%; width: 200%; height: 200%;
            background: linear-gradient(45deg, #38bdf8, #22c55e, #fbbf24, #6366f1, #ec4899, #38bdf8);
            background-size: 400% 400%; animation: floatGlow 15s ease infinite alternate;
            z-index: -2; opacity: 0.15; 
        }
        @keyframes floatGlow {
            0% { background-position: 0% 50%; }
            100% { background-position: 100% 50%; }
        }

        .sidebar { width: 280px; background: var(--card-bg); border-right: 1px solid rgba(255,255,255,0.1); padding: 30px 20px; position: fixed; height: 100vh; z-index: 100; }
        .sidebar h2 { font-family: 'Orbitron', sans-serif; color: var(--accent-blue); font-size: 20px; margin-bottom: 40px; text-align: center; }
        .nav-link { color: #94a3b8; text-decoration: none; padding: 15px 20px; border-radius: 12px; margin-bottom: 10px; display: flex; align-items: center; gap: 12px; transition: 0.3s; }
        .nav-link:hover, .nav-link.active { background: rgba(56, 189, 248, 0.1); color: var(--accent-blue); }

        .main-content { flex: 1; margin-left: 280px; padding: 40px; position: relative; z-index: 1; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; border-bottom: 1px solid rgba(255,255,255,0.1); padding-bottom: 15px; }
        .header h1 { font-size: 22px; font-weight: 800; color: var(--accent-green); font-family: 'Orbitron', sans-serif; }

        .dept-group-header { 
            background: rgba(34, 197, 94, 0.1); color: var(--accent-green); 
            padding: 12px 20px; margin-top: 25px; border-radius: 10px; 
            font-size: 14px; font-weight: 800; border-left: 5px solid var(--accent-green);
            display: flex; align-items: center; gap: 10px;
        }

        .table-container { background: rgba(15, 23, 42, 0.9); border-radius: 20px; padding: 20px; border: 1px solid rgba(255,255,255,0.05); margin-top: 10px; overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; min-width: 800px; }
        th { text-align: left; padding: 15px; color: var(--accent-green); font-size: 11px; text-transform: uppercase; border-bottom: 2px solid rgba(34, 197, 94, 0.2); }
        td { padding: 15px; border-bottom: 1px solid rgba(255,255,255,0.05); font-size: 13px; color: #fff; vertical-align: top; }

        .evidence-img { width: 60px; height: 45px; border-radius: 6px; object-fit: cover; border: 1px solid var(--accent-green); cursor: pointer; transition: 0.3s; }
        .evidence-img:hover { transform: scale(1.1); border-color: #fff; }
        
        /* 🔥 MODIFIED: टेक्स्ट बॉक्सला मर्यादित जागेत बसवणे आणि क्लिकेबल बनवणे */
        .proof-desc { 
            font-size: 12px; color: #cbd5e1; line-height: 1.5; background: rgba(255,255,255,0.03); 
            padding: 10px; border-radius: 8px; margin-bottom: 5px;
            max-width: 220px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
            cursor: pointer; transition: 0.2s;
        }
        .proof-desc:hover {
            background: rgba(56, 189, 248, 0.08);
            color: var(--accent-blue);
        }

        .badge-solved { background: var(--accent-green); color: #000; padding: 2px 8px; border-radius: 4px; font-size: 10px; font-weight: 800; display: inline-block; }

        /* 🧠 --- HIGH-TECH CYBER MODAL POPUP --- */
        .modal-overlay {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(2, 6, 23, 0.85); backdrop-filter: blur(10px);
            display: none; align-items: center; justify-content: center; z-index: 10000;
            opacity: 0; transition: opacity 0.3s ease;
        }
        .modal-box {
            background: radial-gradient(circle at top left, #0f172a, #020617);
            border: 2px solid rgba(34, 197, 94, 0.4); width: 600px; max-width: 90%;
            border-radius: 24px; padding: 35px; position: relative;
            box-shadow: 0 0 50px rgba(34, 197, 94, 0.15);
            transform: scale(0.8); transition: transform 0.3s ease;
        }
        .modal-overlay.active { display: flex; opacity: 1; }
        .modal-overlay.active .modal-box { transform: scale(1); }

        .modal-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid rgba(34, 197, 94, 0.2); padding-bottom: 15px; margin-bottom: 20px; }
        .modal-header h3 { font-family: 'Orbitron', sans-serif; color: var(--accent-green); font-size: 15px; letter-spacing: 1px; }
        .close-modal { color: #64748b; cursor: pointer; font-size: 20px; transition: 0.3s; }
        .close-modal:hover { color: #ef4444; }

        .modal-body { color: #e2e8f0; font-size: 14.5px; line-height: 1.8; white-space: pre-wrap; background: rgba(2, 6, 23, 0.5); padding: 20px; border-radius: 12px; border: 1px solid rgba(255,255,255,0.03); max-height: 300px; overflow-y: auto; }
        .modal-body::-webkit-scrollbar { width: 4px; }
        .modal-body::-webkit-scrollbar-thumb { background: var(--accent-green); border-radius: 10px; }
        
        .modal-footer { margin-top: 20px; text-align: right; font-size: 11px; color: #64748b; font-family: 'Orbitron', sans-serif; }
    </style>
</head>
<body>
    <aside class="sidebar">
        <h2>SMART_ADMIN</h2>
        <a href="admin_dashboard.jsp" class="nav-link"><i class="fas fa-th-large"></i> Dashboard</a>
        <a href="complaints_menu.jsp" class="nav-link active"><i class="fas fa-clipboard-list"></i> Complaints Center</a>
        <a href="view_feedback.jsp" class="nav-link"><i class="fas fa-star"></i> Feedbacks</a>
        <a href="logout.jsp" class="nav-link" style="margin-top: auto; color: #ef4444;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

    <main class="main-content">
        <div class="header">
            <h1>RESOLVED_HISTORY_LOG</h1>
            <a href="complaints_menu.jsp" style="text-decoration: none; color: var(--accent-blue); font-size: 13px; font-weight: bold;">
                <i class="fas fa-arrow-left"></i> Back to Menu
            </a>
        </div>
        
        <%
            Connection con = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
                
                String sql = "SELECT * FROM complaints WHERE status='Solved' ORDER BY assigned_to ASC, updated_at DESC";
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery();
                
                String currentDept = "";
                boolean hasData = false;

                while(rs.next()){
                    hasData = true;
                    String dept = rs.getString("assigned_to");
                    if(dept == null || dept.isEmpty()) dept = "General";
                    
                    if(!dept.equals(currentDept)) {
                        if(!currentDept.equals("")) { %> </tbody></table></div> <% }
                        currentDept = dept;
        %>
            <div class="dept-group-header">
                <i class="fas fa-building-circle-check"></i> DEPARTMENT: <%= currentDept.toUpperCase() %>
            </div>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th width="5%">ID</th>
                            <th width="12%">Category</th>
                            <th width="23%">User Complaint</th> 
                            <th width="23%">Resolution Detail</th> 
                            <th width="10%">Proof</th>
                            <th width="17%">Solved At</th>
                            <th width="10%">Status</th>
                        </tr>
                    </thead>
                    <tbody>
        <%          }
                    int id = rs.getInt("id");
                    String userDesc = rs.getString("description");
                    String resPhoto = rs.getString("resolution_photo");
                    String resDesc = rs.getString("resolution_desc");
                    java.sql.Timestamp solvedTime = rs.getTimestamp("updated_at");

                    // 🔥 जावास्क्रिप्ट सुरक्षित स्ट्रिंग रिप्लेसमेंट
                    String safeUserDesc = (userDesc != null) ? userDesc.replace("\\", "\\\\").replace("'", "\\'").replace("\"", "\\\"").replace("\r", "").replace("\n", "\\n") : "No description.";
                    String safeResDesc = (resDesc != null) ? resDesc.replace("\\", "\\\\").replace("'", "\\'").replace("\"", "\\\"").replace("\r", "").replace("\n", "\\n") : "No resolution detail provided.";
        %>
                    <tr>
                        <td style="color: var(--accent-blue); font-weight: bold;">#<%= id %></td>
                        <td style="font-weight: 600;"><%= rs.getString("category") %></td>
                        
                        <td>
                            <div class="proof-desc" style="color: #94a3b8; border-left: 2px solid #334155;" onclick="openHistoryModal('<%= id %>', 'USER COMPLAINT LOG', '<%= safeUserDesc %>')" title="Click to view full description">
                                <%= (userDesc != null) ? userDesc : "No description." %>
                            </div>
                        </td>
                        <td>
                            <div class="proof-desc" style="border-left: 2px solid var(--accent-green); background: rgba(34, 197, 94, 0.05);" onclick="openHistoryModal('<%= id %>', '<%= currentDept.toUpperCase() %> RESOLUTION LOG', '<%= safeResDesc %>')" title="Click to view full details">
                                <%= (resDesc != null) ? resDesc : "No resolution detail provided." %>
                            </div>
                        </td>
                        
                        <td style="text-align: center;">
                            <% if(resPhoto != null && !resPhoto.isEmpty() && !resPhoto.equals("no_image.png")) { %>
                                <a href="<%= request.getContextPath() %>/uploads/<%= resPhoto %>" data-lightbox="proof-<%= id %>">
                                    <img src="<%= request.getContextPath() %>/uploads/<%= resPhoto %>" class="evidence-img" alt="Proof">
                                </a>
                            <% } else { %> 
                                <i class="fas fa-image-slash" style="color: #4b5563; font-size: 20px;" title="No Proof Provided"></i> 
                            <% } %>
                        </td>
                        <td style="font-size:11px; color:#94a3b8;"><%= (solvedTime != null) ? solvedTime : "N/A" %></td>
                        <td><span class="badge-solved">SOLVED</span></td>
                    </tr>
        <%      } 
                if(!hasData) { %>
                    <div style="text-align: center; padding: 100px 0; color: #64748b;">
                        <i class="fas fa-clipboard-check" style="font-size: 50px; margin-bottom: 20px; opacity: 0.3;"></i>
                        <h3>No Resolved Cases Found</h3>
                    </div>
                <% } else { %>
                    </tbody></table></div>
                <% }
            } catch(Exception e) { 
                out.println("<p style='color:red;'>System Error: " + e.getMessage() + "</p>"); 
            } finally { 
                con.close();
            } 
        %>
    </main>

    <div class="modal-overlay" id="historyModal">
        <div class="modal-box">
            <div class="modal-header">
                <h3 id="modalTitle">LOG VIEWER</h3>
                <i class="fas fa-times close-modal" onclick="closeHistoryModal()"></i>
            </div>
            <div class="modal-body" id="modalMessage">
                </div>
            <div class="modal-footer">
                <i class="fas fa-shield-halved"></i> Secured Admin Archives
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/lightbox2/2.11.4/js/lightbox.min.js"></script>
    <script>
        lightbox.option({ 'resizeDuration': 200, 'wrapAround': true, 'albumLabel': "Resolution Proof %1 of %2" });

        // 🔥 DYNAMIC POPUP LOGIC FOR HISTORY LOG
        function openHistoryModal(ticketId, titleText, fullMessage) {
            const modal = document.getElementById("historyModal");
            document.getElementById("modalTitle").innerHTML = "CASE #" + ticketId + " | " + titleText;
            
            let formattedMessage = fullMessage.replace(/\\n/g, '\n');
            document.getElementById("modalMessage").innerText = formattedMessage;
            
            modal.style.display = "flex";
            setTimeout(() => {
                modal.classList.add("active");
            }, 10);
        }

        function closeHistoryModal() {
            const modal = document.getElementById("historyModal");
            modal.classList.remove("active");
            setTimeout(() => {
                modal.style.display = "none";
            }, 300);
        }

        window.onclick = function(event) {
            const modal = document.getElementById("historyModal");
            if (event.target === modal) {
                closeHistoryModal();
            }
        }
    </script>
</body>
</html>