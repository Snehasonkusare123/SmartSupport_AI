package com.smartsupport.dept;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;

@WebServlet("/DeptResolveServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 50   // 50MB
)
public class DeptResolveServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // फॉर्ममधून डेटा मिळवा
        String complaintId = request.getParameter("complaint_id");
        String desc = request.getParameter("desc");
        Part filePart = request.getPart("proof_photo");
        
        String fileName = "no_proof.png"; // डीफॉल्ट इमेज नाव

        // १. इमेज सेव्ह करण्याचे लॉजिक (Optional)
        try {
            if (filePart != null && filePart.getSize() > 0) {
                fileName = "proof_" + complaintId + "_" + System.currentTimeMillis() + ".jpg";
                
                // तुझ्या फोल्डरचा पाथ (खात्री कर की हा फोल्डर तुझ्या PC मध्ये आहे)
                String uploadPath = "C:/SmartSupport_Uploads/resolutions/";
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdirs(); // फोल्डर नसेल तर तयार करेल
                
                filePart.write(uploadPath + fileName);
            }
        } catch (Exception e) {
            System.out.println("Image Upload Error: " + e.getMessage());
        }

        // २. डेटाबेस अपडेट लॉजिक
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            // स्टेटस बदलून 'Solved' करा आणि रिझोल्यूशन मेसेज टाका
            String sql = "UPDATE complaints SET status='Solved', resolution_desc=?, resolution_photo=?, updated_at=NOW() WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, desc);
            ps.setString(2, fileName);
            ps.setInt(3, Integer.parseInt(complaintId));
            
            int rowsAffected = ps.executeUpdate();
            con.close();

            
            if (rowsAffected > 0) {
              
                response.sendRedirect("Department/dept_view_complaints.jsp?status=solved");
            } else {
                response.sendRedirect("Department/dept_view_complaints.jsp?error=fail");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            // एरर आला तरी ब्लँक पेज नको, मेसेजसह रिडायरेक्ट करा
            response.sendRedirect("Department/dept_view_complaints.jsp?error=" + e.getMessage());
        }
    }
}