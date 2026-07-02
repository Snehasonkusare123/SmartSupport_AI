import java.io.*;
import java.net.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/AIChatServlet")
public class AIChatServlet extends HttpServlet {
    // १. कोडमधून की काढून टाकली, फक्त URL तशीच ठेवली आहे.
    private static final String GROQ_URL = "https://api.groq.com/openai/v1/chat/completions";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/plain;charset=UTF-8");
        
        String userMsg = request.getParameter("message");
        String aiFinalResponse = "";

        // सुरक्षा तपासणी: जर मेसेज रिकामी असेल तर पुढे जाऊ नका
        if (userMsg == null || userMsg.trim().isEmpty()) {
            response.getWriter().write("Please say something! I am here to help.");
            return;
        }

        // १. जर युजरने तक्रार ID (Ticket ID) विचारला असेल (उदा. 101, #101)
        if (userMsg.matches(".*\\d+.*")) {
            String ticketId = userMsg.replaceAll("[^0-9]", "");
            aiFinalResponse = getComplaintStatusFromDB(ticketId);
        }

        // २. जर स्टेटस सापडला नाही किंवा रिकामी असेल, तर web.xml मधून की आणून Groq AI ला विचारा
        if (aiFinalResponse == null || aiFinalResponse.trim().isEmpty()) {
            // इथे web.xml मधील GROQ_SECRET_KEY रीड केली जाईल
            String apiKey = getServletContext().getInitParameter("GROQ_SECRET_KEY");
            aiFinalResponse = callGroqAI(userMsg, apiKey);
        }

        response.getWriter().write(aiFinalResponse);
    }

    // --- डेटाबेस मधून स्टेटस शोधण्याचे फंक्शन (जसेच्या तसे) ---
    private String getComplaintStatusFromDB(String id) {
        String statusInfo = "";
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/smartsupport", "root", "Sneha@0109");
            
            String sql = "SELECT status, category FROM complaints WHERE id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, id);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                statusInfo = "System Update: Your complaint regarding '" + rs.getString("category") + 
                             "' (Ticket ID: #" + id + ") is currently in [" + rs.getString("status") + "] status.";
            }
            rs.close();
            ps.close();
            con.close();
        } catch (Exception e) {
            System.out.println("❌ DB Error: " + e.getMessage());
            e.printStackTrace();
        }
        return statusInfo;
    }

    // --- Groq AI ला कॉल करण्याचे फंक्शन (फक्त apiKey पॅरामीटर जोडला आहे) ---
    private String callGroqAI(String userText, String apiKey) {
        try {
            URL url = new URL(GROQ_URL);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            
            // इथे कोडमधील वेरिएबल ऐवजी पास्ड (Passed) apiKey वापरली आहे
            conn.setRequestProperty("Authorization", "Bearer " + apiKey);
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setDoOutput(true);

            // मजबूत आणि स्पष्ट System Prompt
            String systemInstruction = 
                "You are 'SmartSupport Assistant', the official AI chatbot for the 'Smart Complaint & Support System' project. " +
                "This project is developed to help citizens register and track complaints related to Municipal, MSEB (Electricity), and the Water Department. " +
                "Key features of this project include: 24/7 AI chatbot assistance, Real-time Complaint Tracking using Ticket IDs, Automated Ticket Generation, and NLP-based Severity Analysis. " +
                "If the user says 'hii', 'hello', or greets you, greet them back warmly and ask how you can help them with their complaints. " +
                "If they ask 'how are you', reply politely as an AI. " +
                "If they ask about the project, explain the above features proudly. Always be polite, helpful, and concise.";

            JSONObject jsonBody = new JSONObject();
            jsonBody.put("model", "llama-3.1-8b-instant"); 

            JSONArray messages = new JSONArray();
            
            // System Role
            JSONObject systemMessage = new JSONObject();
            systemMessage.put("role", "system");
            systemMessage.put("content", systemInstruction);
            messages.put(systemMessage);

            // User Role
            JSONObject userMessage = new JSONObject();
            userMessage.put("role", "user");
            userMessage.put("content", userText);
            messages.put(userMessage);

            jsonBody.put("messages", messages);

            // रिक्वेस्ट पाठवा
            try (OutputStream os = conn.getOutputStream()) {
                os.write(jsonBody.toString().getBytes("utf-8"));
            }

            int responseCode = conn.getResponseCode();
            InputStream is;
            
            if (responseCode >= 200 && responseCode < 300) {
                is = conn.getInputStream();
            } else {
                is = conn.getErrorStream();
                BufferedReader br = new BufferedReader(new InputStreamReader(is, "utf-8"));
                StringBuilder errResponse = new StringBuilder();
                String line;
                while ((line = br.readLine()) != null) {
                    errResponse.append(line.trim());
                }
                System.out.println("❌ GROQ API ERROR CODE: " + responseCode);
                System.out.println("❌ GROQ API ERROR DETAIL: " + errResponse.toString());
                
                return "I am experiencing a connection setup issue with my AI engine. (Error Code: " + responseCode + ")";
            }

            // रिस्पॉन्स वाचणे
            BufferedReader br = new BufferedReader(new InputStreamReader(is, "utf-8"));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) {
                response.append(line.trim());
            }
            br.close();

            // JSON मधून रिस्पॉन्स टेक्स्ट बाहेर काढणे
            JSONObject jsonResponse = new JSONObject(response.toString());
            return jsonResponse.getJSONArray("choices")
                               .getJSONObject(0)
                               .getJSONObject("message")
                               .getString("content");

        } catch (Exception e) {
            System.out.println("❌ EXCEPTION IN AI CHAT: " + e.getMessage());
            e.printStackTrace();
            return "I am currently having trouble connecting to my AI brain. Please try again later!";
        }
    }
}