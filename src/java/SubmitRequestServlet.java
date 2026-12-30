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

@WebServlet(name = "SubmitRequestServlet", urlPatterns = {"/SubmitRequestServlet"})
public class SubmitRequestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int customerId = (Integer) session.getAttribute("customerId");
        int bookingId = Integer.parseInt(request.getParameter("bookingId"));
        String type = request.getParameter("type"); // Cancel or Extend
        String newEndDate = request.getParameter("newEndDate");
        String reason = request.getParameter("reason");

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "INSERT INTO BookingRequest (bookingID, customerID, requestType, newEndDate, reason, status, requestDate) " +
                             "VALUES (?, ?, ?, ?, ?, 'Pending', ?)";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, bookingId);
                pstmt.setInt(2, customerId);
                pstmt.setString(3, type);
                if ("Extend".equalsIgnoreCase(type) && newEndDate != null && !newEndDate.isEmpty()) {
                    pstmt.setDate(4, Date.valueOf(newEndDate));
                } else {
                    pstmt.setNull(4, java.sql.Types.DATE);
                }
                pstmt.setString(5, reason);
                pstmt.setDate(6, Date.valueOf(LocalDate.now()));
                pstmt.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("MyBookingsServlet");
    }
}