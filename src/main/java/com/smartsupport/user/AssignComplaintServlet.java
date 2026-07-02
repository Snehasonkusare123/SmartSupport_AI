package com.smartsupport.user;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/Admin/AssignComplaintServlet")
public class AssignComplaintServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // १. Parameters मिळवा
        String complaintIdStr = request.getParameter("complaint_id");
        String dept = request.getParameter("department");

        // २. जर डेटा रिकामा असेल तर आधीच थांबवा
        if (complaintIdStr == null || dept == null) {
            response.sendRedirect("assign_complaints.jsp?assign=fail");
            return;
        }

        Connection con = null;
        try {
            int complaintId = Integer.parseInt(complaintIdStr); // ID ला Integer मध्ये बदलले

            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            // ✅ SQL Query - assigned_to अपडेट करा आणि स्टेटस 'In-Progress' करा
            String sql = "UPDATE complaints SET assigned_to=?, status='In-Progress', updated_at=NOW() WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            
            ps.setString(1, dept);
            ps.setInt(2, complaintId); // ps.setString ऐवजी ps.setInt वापरले (चांगली पद्धत)
            
            int result = ps.executeUpdate();
            
            if (result > 0) {
                
                response.sendRedirect(request.getContextPath() + "/Admin/assign_complaints.jsp?assign=success");
            } else {
                response.sendRedirect(request.getContextPath() + "/Admin/assign_complaints.jsp?assign=fail");
            }
            
            ps.close();
            con.close();
            
        } catch (Exception e) {
            e.printStackTrace();
            // एरर आला तर मेसेज पाठवा
            response.sendRedirect("assign_complaints.jsp?error=" + e.getMessage());
        }
    }
}