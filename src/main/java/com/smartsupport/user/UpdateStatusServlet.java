package com.smartsupport.user;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.smartsupport.util.EmailUtil;

@WebServlet("/Admin/UpdateStatusServlet")
public class UpdateStatusServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
    
        String complaintId = request.getParameter("complaint_id");
        String newStatus = request.getParameter("new_status"); 

        Connection con = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
         
            String userEmail = "";
            String userName = "";
            String category = "";
            
            String getUserSql = "SELECT u.email, u.fullName, c.category FROM complaints c JOIN users u ON c.user_email = u.email WHERE c.id = ?";
            PreparedStatement psUser = con.prepareStatement(getUserSql);
            psUser.setString(1, complaintId);
            ResultSet rs = psUser.executeQuery();
            
            if(rs.next()){
                userEmail = rs.getString("email");
                userName = rs.getString("fullName");
                category = rs.getString("category");
            }
            rs.close();
            psUser.close();
            
            
            String dbStatus = "Resolved".equalsIgnoreCase(newStatus) ? "Solved" : newStatus;
            
            String sql = "UPDATE complaints SET status=?, updated_at=NOW() WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, dbStatus);
            ps.setString(2, complaintId);
            
            int result = ps.executeUpdate();
            ps.close();
            
            if (result > 0) {
                String subject = "";
                String body = "";

               
                if ("Solved".equals(dbStatus)) {
                    subject = "Complaint Resolved ✅ - ID: #" + complaintId;
                    body = "Dear " + userName + ",\n\n"
                                + "We are pleased to inform you that your complaint regarding '" + category + "' (ID: #" + complaintId + ") has been successfully RESOLVED.\n\n"
                                + "Our team has processed your request and closed the ticket. You can view the details on your dashboard.\n\n"
                                + "Thank you for your patience.\n\n"
                                + "Best Regards,\n"
                                + "SmartSupport AI Administration";
                } else if ("In-Progress".equals(dbStatus)) {
                    subject = "Update: In-Progress 🛠️ - ID: #" + complaintId;
                    body = "Dear " + userName + ",\n\n"
                                + "Your complaint regarding '" + category + "' (ID: #" + complaintId + ") is now being processed.\n\n"
                                + "Our team is actively working on it. You will be notified once it is resolved.\n\n"
                                + "Best Regards,\n"
                                + "Technical Support Team";
                } else {
                    subject = "Complaint Status Update - ID: #" + complaintId;
                    body = "Dear " + userName + ",\n\n"
                                + "Your complaint regarding '" + category + "' (ID: #" + complaintId + ") is currently marked as PENDING.\n\n"
                                + "Our administrative team is reviewing the details.\n\n"
                                + "Best Regards,\n"
                                + "SmartSupport AI Team";
                }
                
                
                try {
                    EmailUtil.sendEmail(userEmail, subject, body);
                } catch (Exception e) {
                    e.printStackTrace(); 
                }

               
                try {
                    String notifSql = "INSERT INTO notifications (user_email, subject, message) VALUES (?, ?, ?)";
                    PreparedStatement psNotif = con.prepareStatement(notifSql);
                    psNotif.setString(1, userEmail);
                    psNotif.setString(2, subject); 
                    psNotif.setString(3, body);    
                    psNotif.executeUpdate();
                    psNotif.close();
                } catch (Exception e) {
                    e.printStackTrace();
                }
                
                response.sendRedirect("view_complaints.jsp?update=success");
            } else {
                response.sendRedirect("view_complaints.jsp?update=fail");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("view_complaints.jsp?error=" + e.getMessage());
        } finally {
            try { if (con != null) con.close(); } catch (Exception ex) { ex.printStackTrace(); }
        }
    }
}