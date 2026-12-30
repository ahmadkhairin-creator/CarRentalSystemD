import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try {
            try (Connection conn = DB.getConnection()) {
                
                // 1. Check STAFF table first
                String staffSql = "SELECT * FROM Staff WHERE name = ? AND password = ?";
                PreparedStatement staffPstmt = conn.prepareStatement(staffSql);
                staffPstmt.setString(1, username);
                staffPstmt.setString(2, password);
                ResultSet staffRs = staffPstmt.executeQuery();
                
                if (staffRs.next()) {
                    // Staff logged in successfully
                    HttpSession session = request.getSession();
                    session.setAttribute("staffName", username);
                    session.setAttribute("role", "staff");
                    response.sendRedirect("admin_dashboard.jsp");
                    return;
                }

                // 2. If not staff, check CUSTOMER table
                String custSql = "SELECT * FROM Customer WHERE name = ? AND password = ?";
                PreparedStatement custPstmt = conn.prepareStatement(custSql);
                custPstmt.setString(1, username);
                custPstmt.setString(2, password);
                ResultSet custRs = custPstmt.executeQuery();
                
                if (custRs.next()) {
                    // Customer logged in successfully
                    HttpSession session = request.getSession();
                    session.setAttribute("customerId", custRs.getInt("customerID"));
                    session.setAttribute("customerName", custRs.getString("name"));
                    session.setAttribute("role", "customer");
                    response.sendRedirect("HomeServlet");
                    return;
                }

                // 3. Neither matched
                request.setAttribute("error", "Invalid username/name or password.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}