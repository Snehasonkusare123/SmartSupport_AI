<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String myDept = (String) session.getAttribute("deptName");
    if (myDept == null) { response.sendRedirect("dept_login.jsp"); return; }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Tasks | Dept Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@600&family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        :root { --bg: #020617; --card: #0f172a; --accent: #fbbf24; --blue: #38bdf8; --green: #22c55e; }
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        body { background: var(--bg); color: white; display: flex; min-height: 100vh; }
        
        /* Sidebar */
        .sidebar { width: 280px; background: var(--card); height: 100vh; position: fixed; padding: 30px 20px; border-right: 1px solid rgba(251, 191, 36, 0.1); }
        .sidebar h2 { font-family: 'Orbitron'; color: var(--accent); font-size: 20px; margin-bottom: 50px; text-align: center; }
        .nav-link { color: #94a3b8; text-decoration: none; padding: 15px 20px; border-radius: 12px; display: flex; align-items: center; gap: 12px; margin-bottom: 10px; transition: 0.3s; }
        .nav-link.active { background: rgba(56, 189, 248, 0.1); color: var(--blue); }

        /* Main Content */
        .main-content { flex: 1; margin-left: 280px; padding: 40px; }
        h1 { font-family: 'Orbitron'; color: var(--blue); margin-bottom: 30px; font-size: 24px; }

        .task-card { background: var(--card); border-radius: 20px; padding: 25px; margin-bottom: 20px; border: 1px solid rgba(255,255,255,0.05); display: flex; justify-content: space-between; align-items: center; transition: 0.3s; }
        .info h3 { color: var(--blue); margin-bottom: 5px; }
        .info p { color: #94a3b8; font-size: 14px; max-width: 450px; }

        /* Action Controls */
        .action-group { display: flex; gap: 15px; align-items: center; }
        
        .quick-status-form { display: flex; align-items: center; gap: 8px; background: #1e293b; padding: 5px 10px; border-radius: 12px; border: 1px solid #334155; }
        select { background: transparent; color: white; border: none; font-size: 13px; outline: none; cursor: pointer; padding: 5px; }
        .btn-sync { background: var(--blue); color: #000; border: none; width: 30px; height: 30px; border-radius: 8px; cursor: pointer; display: flex; align-items: center; justify-content: center; transition: 0.3s; }
        .btn-sync:hover { transform: rotate(180deg); }

        .btn-solve { background: linear-gradient(135deg, #22c55e, #16a34a); color: white; border: none; padding: 12px 20px; border-radius: 12px; cursor: pointer; font-weight: 800; font-size: 12px; display: flex; align-items: center; gap: 8px; }
        .btn-solve:hover { box-shadow: 0 0 15px rgba(34, 197, 94, 0.4); }

        /* Professional Modal Design */
        #solveModal { display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(2, 6, 23, 0.85); z-index:1000; align-items:center; justify-content:center; backdrop-filter: blur(12px); }
        .modal-content { background: #0f172a; width: 550px; padding: 40px; border-radius: 30px; border: 1px solid rgba(56, 189, 248, 0.3); box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5); position: relative; animation: modalPop 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275); }
        @keyframes modalPop { from { transform: scale(0.8); opacity: 0; } to { transform: scale(1); opacity: 1; } }
        
        .modal-content h2 { font-family: 'Orbitron'; color: var(--blue); margin-bottom: 25px; text-align: center; font-size: 20px; letter-spacing: 1px; }
        .modal-content label { font-size: 11px; color: #64748b; font-weight: 800; text-transform: uppercase; margin-left: 5px; }
        
        textarea { width: 100%; height: 140px; background: #020617; border: 1px solid #1e293b; border-radius: 15px; color: #cbd5e1; padding: 15px; margin: 10px 0 20px; outline: none; resize: none; font-size: 13px; line-height: 1.6; transition: 0.3s; }
        textarea:focus { border-color: var(--blue); box-shadow: 0 0 10px rgba(56, 189, 248, 0.1); }
        
        .file-input-wrapper { background: #020617; border: 1px dashed #334155; padding: 15px; border-radius: 15px; text-align: center; margin-bottom: 25px; }
        .file-input { color: #94a3b8; font-size: 12px; cursor: pointer; }
    </style>
</head>
<body>
    <div class="sidebar">
        <h2>DEPT_PORTAL</h2>
        <a href="dept_dashboard.jsp" class="nav-link"><i class="fas fa-th-large"></i> Dashboard</a>
        <a href="dept_view_complaints.jsp" class="nav-link active"><i class="fas fa-clipboard-list"></i> My Tasks</a>
        <a href="dept_view_solved.jsp" class="nav-link"><i class="fas fa-check-double"></i> Solved Cases</a>
        <a href="dept_logout.jsp" class="nav-link" style="margin-top: auto; color: #ef4444;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>

    <div class="main-content">
        <h1>MY_ACTIVE_TASKS</h1>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
                String sql = "SELECT * FROM complaints WHERE assigned_to=? AND status != 'Solved' ORDER BY created_at DESC";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setString(1, myDept);
                ResultSet rs = ps.executeQuery();
                while(rs.next()){
                    String currentStatus = rs.getString("status");
        %>
        <div class="task-card">
            <div class="info">
                <h3>#<%= rs.getInt("id") %> - <%= rs.getString("category") %></h3>
                <p><%= rs.getString("description") %></p>
                <div style="margin-top:10px; font-size:11px; color:var(--accent);">Current: <b><%= currentStatus %></b></div>
            </div>
            
            <div class="action-group">
                <form action="<%= request.getContextPath() %>/UpdateStatusServlet" method="post" class="quick-status-form">
                    <input type="hidden" name="complaint_id" value="<%= rs.getInt("id") %>">
                    <select name="new_status">
                        <option value="Pending" <%= currentStatus.equals("Pending")?"selected":"" %>>Pending</option>
                        <option value="In-Progress" <%= currentStatus.equals("In-Progress")?"selected":"" %>>In-Progress</option>
                    </select>
                    <button type="submit" class="btn-sync" title="Sync Status"><i class="fas fa-sync-alt"></i></button>
                </form>

                <button class="btn-solve" onclick="openSolveModal('<%= rs.getInt("id") %>')">
                    <i class="fas fa-check-circle"></i> SOLVE
                </button>
            </div>
        </div>
        <% } con.close(); } catch(Exception e) { out.println(e.getMessage()); } %>
    </div>

    <!-- Solve Modal -->
    <div id="solveModal">
        <div class="modal-content">
            <h2><i class="fas fa-shield-alt"></i> RESOLUTION_HUB</h2>
            <form action="<%= request.getContextPath() %>/UpdateStatusServlet" method="post" enctype="multipart/form-data">
                <input type="hidden" name="complaint_id" id="modal_id">
                <input type="hidden" name="new_status" value="Solved">
                
                <label>Resolution Summary (Optional):</label>
                <textarea name="res_desc" id="res_desc_area" placeholder="Describe the work done here..."></textarea>
                
                <label>Visual Proof / Completion Photo (Optional):</label>
                <div class="file-input-wrapper">
                    <i class="fas fa-cloud-upload-alt" style="color: var(--blue); margin-bottom: 10px; display: block; font-size: 20px;"></i>
                    <input type="file" name="res_photo" class="file-input" accept="image/*">
                </div>
                
                <div style="display: flex; gap: 15px;">
                    <button type="submit" class="btn-solve" style="flex: 2; justify-content: center; height: 50px;">
                        <i class="fas fa-paper-plane"></i> FINALIZE & CLOSE
                    </button>
                    <button type="button" onclick="closeModal()" style="flex: 1; background: rgba(255,255,255,0.05); border: 1px solid #334155; color: white; border-radius: 12px; cursor: pointer; font-weight: 600;">CANCEL</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openSolveModal(id) {
            document.getElementById('modal_id').value = id;
            
            // ✅ Professional Auto-fill Message in English
            const autoMessage = "Hello,\n\nGood morning! We are pleased to inform you that your complaint (Ticket ID: #" + id + ") has been successfully resolved by our department. We sincerely apologize for the inconvenience caused to you. Your satisfaction is our priority.\n\nThank you for your patience.\n- SmartSupport Authority";
            
            document.getElementById('res_desc_area').value = autoMessage;
            document.getElementById('solveModal').style.display = 'flex';
        }

        function closeModal() {
            document.getElementById('solveModal').style.display = 'none';
        }

        // Close modal when clicking outside
        window.onclick = function(event) {
            let modal = document.getElementById('solveModal');
            if (event.target == modal) {
                closeModal();
            }
        }

        const urlParams = new URLSearchParams(window.location.search);
        if(urlParams.get('status') === 'updated') {
            Swal.fire({ 
                title: 'Operation Successful!', 
                text: 'The task status has been updated and synchronized.', 
                icon: 'success', 
                background: '#0f172a', 
                color: '#fff', 
                confirmButtonColor: '#38bdf8' 
            });
        }
    </script>
</body>
</html>