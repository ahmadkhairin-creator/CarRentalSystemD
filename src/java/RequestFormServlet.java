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

@WebServlet(name = "RequestFormServlet", urlPatterns = {"/RequestFormServlet"})
public class RequestFormServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String bookingIdStr = request.getParameter("bookingId");
        String type = request.getParameter("type"); // Cancel or Extend

        String model = "-", plateNo = "-", startDate = "-", endDate = "-", status = "-";
        double totalAmount = 0;

        try {
            int bookingId = Integer.parseInt(bookingIdStr);
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT v.model, v.plateNo, b.startDate, b.endDate, b.status, b.totalAmount " +
                             "FROM Booking b JOIN Vehicle v ON b.vehicleID = v.vehicleID WHERE b.bookingID = ?";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, bookingId);
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    model = rs.getString("model");
                    plateNo = rs.getString("plateNo");
                    startDate = String.valueOf(rs.getDate("startDate"));
                    endDate = String.valueOf(rs.getDate("endDate"));
                    status = rs.getString("status");
                    totalAmount = rs.getDouble("totalAmount");
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("bookingId", bookingIdStr);
        request.setAttribute("type", type);
        request.setAttribute("model", model);
        request.setAttribute("plateNo", plateNo);
        request.setAttribute("startDate", startDate);
        request.setAttribute("endDate", endDate);
        request.setAttribute("status", status);
        request.setAttribute("totalAmount", totalAmount);
        request.getRequestDispatcher("request_form.jsp").forward(request, response);
    }
}