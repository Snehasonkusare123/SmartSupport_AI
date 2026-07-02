package com.smartsupport.user;

import java.io.*;
import java.sql.*;
import java.util.*;
import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;
import com.smartsupport.util.EmailUtil;

@WebServlet("/User/SubmitComplaint")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,
    maxFileSize = 1024 * 1024 * 10,
    maxRequestSize = 1024 * 1024 * 50
)
public class SubmitComplaintServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String userEmail = (String) session.getAttribute("userEmail");
        
        String domain = request.getParameter("domain");
        String category = request.getParameter("category");
        String description = request.getParameter("description");
        
        // 🔥 FIXED PATH 
        String uploadPath = System.getProperty("user.home") + File.separator + "SmartSupportUploads";
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) uploadDir.mkdir();
        
        // --- MULTIPLE PHOTO LOGIC ---
        String[] photoNames = {"", "", ""}; 
        int photoCount = 0;
        
     
        Collection<Part> parts = request.getParts();
        for (Part part : parts) {
          
            if (part.getName().equals("complaint_photo") && part.getSize() > 0) {
                if (photoCount < 3) {
                    String fileName = System.currentTimeMillis() + "_photo_" + photoCount + "_" + part.getSubmittedFileName();
                    part.write(uploadPath + File.separator + fileName);
                    photoNames[photoCount] = fileName;
                    photoCount++;
                }
            }
        }
        
        // --- AUDIO LOGIC ---
        String audioName = "";
        Part audioPart = request.getPart("complaint_audio");
        if (audioPart != null && audioPart.getSize() > 0) {
            audioName = System.currentTimeMillis() + "_audio_" + audioPart.getSubmittedFileName();
            audioPart.write(uploadPath + File.separator + audioName);
        }
        
        Connection con = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            // ✅ UPDATED QUERY: photo_path1, photo_path2, photo_path3 टाकले आहेत
            String query = "INSERT INTO complaints (user_email, department, category, description, photo_path1, photo_path2, photo_path3, audio_path, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(query);
            ps.setString(1, userEmail);
            ps.setString(2, domain);
            ps.setString(3, category);
            ps.setString(4, description);
            ps.setString(5, photoNames[0]); // Photo 1
            ps.setString(6, photoNames[1]); // Photo 2
            ps.setString(7, photoNames[2]); // Photo 3
            ps.setString(8, audioName);
            ps.setString(9, "Pending"); // Default Status
            
            int result = ps.executeUpdate();

            if (result > 0) {
                String userName = (String) session.getAttribute("userName");
                if(userName == null) userName = "User";

                String subject = "Complaint Registered Successfully ✅";
                String body = "Dear " + userName + ",\n\n"
                            + "Your complaint has been successfully registered in the SmartSupport AI system.\n\n"
                            + "--- STATUS DETAILS ---\n"
                            + "Status : PENDING\n"
                            + "Date   : " + new java.util.Date() + "\n"
                            + "----------------------\n\n"
                            + "Our administrative team has been notified and will begin the resolution process shortly.\n"
                            + "You can track the live status of your complaint on the User Dashboard.\n\n"
                            + "Thank you for using SmartSupport AI.\n\n"
                            + "Best Regards,\n"
                            + "Technical Support Team\n"
                            + "SmartSupport AI Project";

                // Email sending logic
                try {
                    com.smartsupport.util.EmailUtil.sendEmail(userEmail, subject, body);
                } catch (Exception e) {
                    e.printStackTrace();
                }

                // Notification insertion logic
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
                
                String encodedTitle = java.net.URLEncoder.encode(category, "UTF-8");
                response.sendRedirect("submit_complaint.jsp?compSuccess=1&title=" + encodedTitle);
                return;
            } else {
                response.sendRedirect("submit_complaint.jsp?error=1");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error: " + e.getMessage());
        } finally {
            try { if(con != null) con.close(); } catch(Exception e) {}
        }
    }
}