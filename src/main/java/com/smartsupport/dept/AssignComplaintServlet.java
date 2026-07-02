package com.smartsupport.dept;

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

@WebServlet("/AssignComplaintServlet")
public class AssignComplaintServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        String id = request.getParameter("complaint_id");
        String deptName = request.getParameter("department"); 

        Connection con = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            String userEmail = null;
            
            // १. युजरचा ईमेल आयडी शोधणे
            String sqlGetUser = "SELECT user_email FROM complaints WHERE id = ?";
            PreparedStatement psUser = con.prepareStatement(sqlGetUser);
            psUser.setInt(1, Integer.parseInt(id));
            ResultSet rsUser = psUser.executeQuery();
            if (rsUser.next()) {
                userEmail = rsUser.getString("user_email");
            }
            rsUser.close();
            psUser.close();
            
            // २. तक्रारीचा status आणि assigned_to अपडेट करणे
            String sql = "UPDATE complaints SET assigned_to = ?, status = 'In-Progress' WHERE id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, deptName);
            ps.setInt(2, Integer.parseInt(id));
            
            int result = ps.executeUpdate();
            ps.close();
            
            if (result > 0) {
                // ३. जर ईमेल चुकून रिकामा असेल तर तो कम्प्लेंट वरून ओळखून सुरक्षित ठेवणे
                if (userEmail == null || userEmail.trim().isEmpty()) {
                    userEmail = "user@smartsupport.com";
                }
                
                // ४. notifications टेबलमध्ये अचूक 'user_email' नुसार मेसेज इन्सर्ट करणे
                String sqlNotify = "INSERT INTO notifications (user_email, subject, message, is_read, created_at) VALUES (?, ?, ?, 0, NOW())";
                PreparedStatement psNotify = con.prepareStatement(sqlNotify);
                
                String subjectText = "Complaint Assigned to " + deptName;
                String messageText = "Hello,\n\nYour complaint (Ticket ID: #" + id + ") has been successfully reviewed by our Admin and assigned to the " + deptName + " Department.\n\nIt is currently [In-Progress] and the department team will solve it as soon as possible.";
                
                psNotify.setString(1, userEmail);
                psNotify.setString(2, subjectText);
                psNotify.setString(3, messageText);
                psNotify.executeUpdate();
                psNotify.close();
              
                response.sendRedirect("assign_complaints.jsp?assign=success");
            } else {
                response.sendRedirect("assign_complaints.jsp?assign=error");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("assign_complaints.jsp?assign=server_error");
        } finally {
            try { if(con != null) con.close(); } catch(Exception ex) {}
        }
    }
}