package com.smartsupport.user;


import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;

@WebServlet("/image")
public class ImageServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {

        String fileName = request.getParameter("name");

        String path = System.getProperty("user.home") + File.separator + "SmartSupportUploads" + File.separator + fileName;

        File file = new File(path);

        if (file.exists()) {

            if(fileName.endsWith(".png")) response.setContentType("image/png");
            else if(fileName.endsWith(".jpg") || fileName.endsWith(".jpeg")) response.setContentType("image/jpeg");

            FileInputStream fis = new FileInputStream(file);
            OutputStream os = response.getOutputStream();

            byte[] buffer = new byte[4096];
            int bytes;

            while ((bytes = fis.read(buffer)) != -1) {
                os.write(buffer, 0, bytes);
            }

            fis.close();
            os.close();
        }
    }
}
