package com.smartsupport.dept;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

@WebServlet("/UpdateStatusServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class UpdateStatusServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // १. फॉर्ममधून डेटा मिळवणे
        String id = request.getParameter("complaint_id");
        String newStatus = request.getParameter("new_status");
        String resolutionDesc = request.getParameter("res_desc");
        
        Connection con = null;
        String fileName = null;

        try {
            // २. जर स्टेटस 'Solved' असेल तरच फोटो अपलोड प्रक्रिया करणे
            if ("Solved".equals(newStatus)) {
                Part filePart = request.getPart("res_photo");
                if (filePart != null && filePart.getSize() > 0) {
                    fileName = "res_" + id + "_" + System.currentTimeMillis() + ".jpg";
                    String uploadPath = getServletContext().getRealPath("") + File.separator + "uploads";
                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) {
                        uploadDir.mkdir();
                    }
                    filePart.write(uploadPath + File.separator + fileName);
                }
            }

            // ३. डेटाबेस कनेक्शन
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            // 🔥 [EMAIL UPDATE] complaints टेबलमधून user_email आणि assigned_to मिळवणे
            String userEmail = null;
            String currentDept = "Assigned";
            String sqlGetDetails = "SELECT user_email, assigned_to FROM complaints WHERE id = ?";
            PreparedStatement psDetails = con.prepareStatement(sqlGetDetails);
            psDetails.setInt(1, Integer.parseInt(id));
            ResultSet rsDetails = psDetails.executeQuery();
            if (rsDetails.next()) {
                userEmail = rsDetails.getString("user_email");
                if(rsDetails.getString("assigned_to") != null) {
                    currentDept = rsDetails.getString("assigned_to");
                }
            }
            rsDetails.close();
            psDetails.close();
            
            // ४. SQL क्वेरी तयार करणे
            String query;
            PreparedStatement ps;
            
            if ("Solved".equals(newStatus)) {
                query = "UPDATE complaints SET status = ?, resolution_desc = ?, resolution_photo = ?, updated_at = NOW() WHERE id = ?";
                ps = con.prepareStatement(query);
                ps.setString(1, newStatus);
                ps.setString(2, resolutionDesc);
                ps.setString(3, (fileName != null) ? fileName : "no_image.png");
                ps.setString(4, id);
            } else {
                query = "UPDATE complaints SET status = ?, updated_at = NOW() WHERE id = ?";
                ps = con.prepareStatement(query);
                ps.setString(1, newStatus);
                ps.setString(2, id);
            }

            int result = ps.executeUpdate();
            
            if (result > 0) {
                // 🔥 [EMAIL UPDATE] स्टेटस बदलल्यावर notifications टेबलमध्ये डेटा टाकणे
                if (userEmail != null && !userEmail.trim().isEmpty()) {
                    String sqlNotify = "INSERT INTO notifications (user_email, subject, message, is_read, created_at) VALUES (?, ?, ?, 0, NOW())";
                    PreparedStatement psNotify = con.prepareStatement(sqlNotify);
                    
                    String subjectText = "Complaint Status Update: " + newStatus;
                    String messageText = "";
                    
                    if ("Solved".equals(newStatus)) {
                        messageText = "Hello,\n\nGreat News! Your complaint (Ticket ID: #" + id + ") has been successfully [Resolved/Solved] by the " + currentDept + " Department.\n\nResolution Details: " + resolutionDesc + "\n\nThank you for using SmartSupport AI.";
                    } else {
                        messageText = "Hello,\n\nYour complaint (Ticket ID: #" + id + ") status has been updated to [" + newStatus + "] by the " + currentDept + " Department.\n\nOur team is working on it.";
                    }
                    
                    psNotify.setString(1, userEmail);
                    psNotify.setString(2, subjectText);
                    psNotify.setString(3, messageText);
                    psNotify.executeUpdate();
                    psNotify.close();
                }
              
                response.sendRedirect("Department/dept_view_complaints.jsp?status=updated");
            } else {
                response.sendRedirect("Department/dept_view_complaints.jsp?status=error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("Department/dept_view_complaints.jsp?status=error");
        } finally {
            try { if(con != null) con.close(); } catch(Exception ex) {}
        }
    }
}