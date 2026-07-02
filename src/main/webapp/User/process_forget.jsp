<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String email = request.getParameter("email");
    
    if(email != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            // Email database madhe ahe ka te check karne
            PreparedStatement ps = con.prepareStatement("SELECT * FROM users WHERE email = ?");
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            
            if(rs.next()) {
                // Email sapdla! Session madhe email save kara ani reset page var pathva
                session.setAttribute("resetEmail", email);
                response.sendRedirect("reset_password.jsp");
            } else {
                // Email nahi sapdla
                out.println("<script>alert('System Alert: Access Identity Not Found!'); window.location='forget_password.jsp';</script>");
            }
            con.close();
        } catch(Exception e) {
            out.println("Error: " + e.getMessage());
        }
    }
%>