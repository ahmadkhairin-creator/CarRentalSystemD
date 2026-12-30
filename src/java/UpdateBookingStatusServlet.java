import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "UpdateBookingStatusServlet", urlPatterns = {"/UpdateBookingStatusServlet"})
public class UpdateBookingStatusServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        String vehicleIdStr = request.getParameter("vehicleId");
        String action = request.getParameter("action");

        try {
            int bookingId = Integer.parseInt(idStr);
            int vehicleId = Integer.parseInt(vehicleIdStr);
            try (Connection conn = DB.getConnection()) {
                String sql1 = "UPDATE Booking SET status = ? WHERE bookingID = ?";
                PreparedStatement pstmt1 = conn.prepareStatement(sql1);
                pstmt1.setString(1, action);
                pstmt1.setInt(2, bookingId);
                pstmt1.executeUpdate();

                String vehicleStatus = "Available";
                if ("Approved".equalsIgnoreCase(action)) vehicleStatus = "Rented";
                else if ("Cancelled".equalsIgnoreCase(action) || "Completed".equalsIgnoreCase(action)) vehicleStatus = "Available";

                String sql2 = "UPDATE Vehicle SET maintenanceStatus = ? WHERE vehicleID = ?";
                PreparedStatement pstmt2 = conn.prepareStatement(sql2);
                pstmt2.setString(1, vehicleStatus);
                pstmt2.setInt(2, vehicleId);
                pstmt2.executeUpdate();
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Updated booking ID: " + bookingId + " to status: " + action);
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("BookingListServlet");
    }
}