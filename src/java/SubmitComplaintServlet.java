import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.time.LocalDate;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "SubmitComplaintServlet", urlPatterns = {"/SubmitComplaintServlet"})
public class SubmitComplaintServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int customerId = (Integer) session.getAttribute("customerId");
        String category = request.getParameter("category");
        String description = request.getParameter("description");

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "INSERT INTO Complaints (customerID, description, category, submittedDate, status) VALUES (?, ?, ?, ?, ?)";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, customerId);
                pstmt.setString(2, description);
                pstmt.setString(3, category);
                pstmt.setDate(4, Date.valueOf(LocalDate.now()));
                pstmt.setString(5, "Open");
                pstmt.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("CustomerServiceServlet");
    }
}