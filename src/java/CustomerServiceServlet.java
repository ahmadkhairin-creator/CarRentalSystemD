import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "CustomerServiceServlet", urlPatterns = {"/CustomerServiceServlet"})
public class CustomerServiceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int customerId = (Integer) session.getAttribute("customerId");
        List<String[]> complaints = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT complaintID, category, description, submittedDate, status " +
                             "FROM Complaints WHERE customerID = ? ORDER BY complaintID DESC";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, customerId);
                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] c = new String[5];
                    c[0] = String.valueOf(rs.getInt("complaintID"));
                    c[1] = rs.getString("category");
                    c[2] = rs.getString("description");
                    c[3] = String.valueOf(rs.getDate("submittedDate"));
                    c[4] = rs.getString("status");
                    complaints.add(c);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("complaints", complaints);
        request.getRequestDispatcher("customer_service.jsp").forward(request, response);
    }
}