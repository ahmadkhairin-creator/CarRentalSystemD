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

@WebServlet(name = "ProfileServlet", urlPatterns = {"/ProfileServlet"})
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int customerId = (Integer) session.getAttribute("customerId");

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT name, icNo, phoneNo, licenseNo, password, licenseImage FROM Customer WHERE customerID = ?";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, customerId);
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    request.setAttribute("name", rs.getString("name"));
                    request.setAttribute("icNo", rs.getString("icNo"));
                    request.setAttribute("phoneNo", rs.getString("phoneNo"));
                    request.setAttribute("licenseNo", rs.getString("licenseNo"));
                    request.setAttribute("password", rs.getString("password"));
                    request.setAttribute("licenseImage", rs.getString("licenseImage") != null ? rs.getString("licenseImage") : "");
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.getRequestDispatcher("profile.jsp").forward(request, response);
    }
}