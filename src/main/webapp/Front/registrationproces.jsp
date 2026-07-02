<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%@ page import="com.smartsupport.util.EmailUtil" %>
<%
    String fullName = request.getParameter("fullName");
    String email = request.getParameter("email");
    String gender = request.getParameter("gender");
    String password = request.getParameter("password");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");

        String query = "INSERT INTO users(fullName, email, gender, password) VALUES(?,?,?,?)";
        PreparedStatement ps = con.prepareStatement(query);

        ps.setString(1, fullName);
        ps.setString(2, email);
        ps.setString(3, gender);
        ps.setString(4, password);

        int i = ps.executeUpdate();

       
        if(i > 0) {
            try {
                String subject = "Welcome to SmartSupport AI!";
                String body = "Dear " + fullName + ",\n\n"
                            + "Thank you for registering with SmartSupport AI. Your account has been created successfully.\n\n"
                            + "You can now log in to your dashboard and register your complaints across various domains.\n\n"
                            + "Best Regards,\n"
                            + "SmartSupport AI Team";

             
                com.smartsupport.util.EmailUtil.sendEmail(email, subject, body);
                
            } catch (Exception emailEx) {
               
                emailEx.printStackTrace(); 
            }

         
         response.sendRedirect("registration.jsp?regSuccess=1&uName=" + java.net.URLEncoder.encode(fullName, "UTF-8"));
            
        } else {
            out.println("<h3 style='color:red; text-align:center;'>Registration Failed. Please try again.</h3>");
        }

        con.close();

    } catch(Exception e) {
        out.println("<h3 style='color:red; text-align:center;'>Error: " + e.getMessage() + "</h3>");
    }
%>