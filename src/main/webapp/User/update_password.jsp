<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String email = (String) session.getAttribute("resetEmail");
    String newPass = request.getParameter("newPassword");
    String confirmPass = request.getParameter("confirmPassword");

    if (email == null) {
        response.sendRedirect("forget_password.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { background: #020617; font-family: 'Plus Jakarta Sans', sans-serif; }
    </style>
</head>
<body>

<%
    if (newPass != null && newPass.equals(confirmPass)) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");

            String sql = "UPDATE users SET password = ? WHERE email = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, newPass);
            ps.setString(2, email);

            int result = ps.executeUpdate();

            if (result > 0) {
                session.removeAttribute("resetEmail");
%>
                <script>
                    Swal.fire({
                        title: 'Protocol Success!',
                        text: 'Security Key Updated Successfully',
                        icon: 'success',
                        background: '#0f172a',
                        color: '#fff',
                        confirmButtonColor: '#38bdf8',
                        confirmButtonText: 'Proceed to Login'
                    }).then((result) => {
                        if (result.isConfirmed) {
                            window.location.href = '../Front/login.jsp';
                        }
                    });
                </script>
<%
            } else {
%>
                <script>
                    Swal.fire({
                        title: 'Error!',
                        text: 'Update Failed. Try Again.',
                        icon: 'error',
                        background: '#0f172a',
                        color: '#fff'
                    }).then(() => {
                        window.history.back();
                    });
                </script>
<%
            }
            con.close();
        } catch (Exception e) {
            out.println("System Error: " + e.getMessage());
        }
    } else {
%>
        <script>
            Swal.fire({
                title: 'Mismatch!',
                text: 'Security Keys do not match.',
                icon: 'warning',
                background: '#0f172a',
                color: '#fff'
            }).then(() => {
                window.history.back();
            });
        </script>
<%
    }
%>
</body>
</html>