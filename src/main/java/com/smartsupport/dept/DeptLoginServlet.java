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
import javax.servlet.http.HttpSession;

@WebServlet("/DeptLoginServlet")
public class DeptLoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            String sql = "SELECT * FROM departments WHERE email = ? AND password = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, password);
            
            ResultSet rs = ps.executeQuery();

         // ... लॉगिन क्वेरी सक्सेस झाल्यावर ...
         // rs.next() च्या आत हा कोड रिप्लेस कर
            if (rs.next()) {
                HttpSession session = request.getSession();
                
                // ✅ लॉगिन स्टेटस
                session.setAttribute("isDeptLoggedIn", true);
                
                // ✅ हा डेटा डेटाबेसमधून काढून सेशनमध्ये टाकणे (स्पेलिंग तपासून घे)
                session.setAttribute("email", rs.getString("email")); 
                session.setAttribute("deptName", rs.getString("dept_name"));
                session.setAttribute("deptHead", rs.getString("dept_head"));
                
                System.out.println("Session Set for: " + rs.getString("email")); // Console मध्ये चेक करण्यासाठी
                
                response.sendRedirect("Department/dept_dashboard.jsp");
            } else {
                // ❌ लॉगिन फेल
                response.sendRedirect("Department/dept_login.jsp?error=invalid");
            }
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("Department/dept_login.jsp?error=" + e.getMessage());
        }
    }
}