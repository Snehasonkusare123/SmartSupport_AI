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
import javax.servlet.http.HttpSession;


@WebServlet("/Admin/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        String adminUser = request.getParameter("admin_user");
        String adminPass = request.getParameter("admin_pass");
        
        HttpSession session = request.getSession();

        try {
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            
            String query = "SELECT * FROM admin WHERE username=? AND password=?";
            PreparedStatement ps = con.prepareStatement(query);
            ps.setString(1, adminUser);
            ps.setString(2, adminPass);
            
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
              
                session.setAttribute("adminName", rs.getString("admin_name"));
                session.setAttribute("isAdminLoggedIn", true);
                
              
                response.sendRedirect("admin_dashboard.jsp");
            } else {
               
                response.sendRedirect("admin_login.jsp?error=1");
            }
            
            ps.close();
            con.close();
            
        } catch (Exception e) {
            e.printStackTrace();
            
            response.sendRedirect("admin_login.jsp?error=exception");
        }
    }
}