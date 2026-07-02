package com.smartsupport.user;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;

@WebServlet("/User/SubmitFeedbackServlet") 
public class SubmitFeedbackServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String userEmail = (String) session.getAttribute("userEmail");

      
        String rating = request.getParameter("rating");
        String comment = request.getParameter("comment");

        Connection con = null;
        try {
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");

            
            String sql = "INSERT INTO feedback (user_email, rating, comment) VALUES (?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, userEmail);
            ps.setString(2, rating);
            ps.setString(3, comment);

            int result = ps.executeUpdate();

         // ✅ Hinglish: Feedback save zalya nantar success status sobat redirect kela ahe
            if (result > 0) {
                response.sendRedirect("feedback.jsp?status=success");
            } else {
                response.sendRedirect("feedback.jsp?status=error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("feedback.jsp?msg=exception");
        } finally {
            try { if(con != null) con.close(); } catch(Exception e) {}
        }
    }
}