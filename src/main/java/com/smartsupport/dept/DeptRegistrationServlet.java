package com.smartsupport.dept;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/DeptRegistrationServlet")
public class DeptRegistrationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // १. फॉर्ममधून डेटा मिळवा
        String deptName = request.getParameter("dept_name");
        String deptId = request.getParameter("dept_id");
        String deptHead = request.getParameter("dept_head");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        System.out.println("Registration Attempt for: " + deptName);

        Connection con = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            // ✅ SQL Query - id (Auto Increment) आणि created_at (Default) असल्याने ५ कॉलम्स
            String query = "INSERT INTO departments (dept_id, dept_name, dept_head, email, password) VALUES (?, ?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(query);
            
            ps.setString(1, deptId);
            ps.setString(2, deptName);
            ps.setString(3, deptHead);
            ps.setString(4, email);
            ps.setString(5, password);

            int result = ps.executeUpdate();
            
            if (result > 0) {
                System.out.println("Database Update: Success!");
                // यश आल्यावर मेसेजसह पुन्हा रजिस्ट्रेशन पेजवर पाठवा
                response.sendRedirect(request.getContextPath() + "/Department/dept_registration.jsp?status=success");
            } else {
                System.out.println("Database Update: Failed (No rows affected)");
                response.sendRedirect(request.getContextPath() + "/Department/dept_registration.jsp?status=error");
            }

        } catch (Exception e) {
            System.err.println("SQL Exception: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/Department/dept_registration.jsp?status=error");
        } finally {
            try { 
                if(con != null) con.close(); 
            } catch(Exception ex) {
                ex.printStackTrace();
            }
        }
    }
}