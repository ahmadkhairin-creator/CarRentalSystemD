import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "RefundDepositServlet", urlPatterns = {"/RefundDepositServlet"})
public class RefundDepositServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int paymentId = Integer.parseInt(request.getParameter("paymentId"));
        int bookingId = Integer.parseInt(request.getParameter("bookingId"));
        double amount = Double.parseDouble(request.getParameter("amount"));

        try {
            try (Connection conn = DB.getConnection()) {
                String updPay = "UPDATE Payment SET status = 'Refunded' WHERE paymentID = ?";
                PreparedStatement updPayStmt = conn.prepareStatement(updPay);
                updPayStmt.setInt(1, paymentId);
                updPayStmt.executeUpdate();

                String refundSql = "INSERT INTO Payment (bookingID, amount, paymentMethod, paymentType, status, paymentDate) VALUES (?, ?, 'Refund', 'Refund', 'Refunded', ?)";
                PreparedStatement refundStmt = conn.prepareStatement(refundSql);
                refundStmt.setInt(1, bookingId);
                refundStmt.setDouble(2, amount);
                refundStmt.setDate(3, Date.valueOf(LocalDate.now()));
                refundStmt.executeUpdate();

                int vehicleId = 0;
                PreparedStatement vStmt = conn.prepareStatement("SELECT vehicleID FROM Booking WHERE bookingID = ?");
                vStmt.setInt(1, bookingId);
                ResultSet vRs = vStmt.executeQuery();
                if (vRs.next()) vehicleId = vRs.getInt("vehicleID");

                if (vehicleId > 0) {
                    PreparedStatement freeV = conn.prepareStatement("UPDATE Vehicle SET maintenanceStatus = 'Available' WHERE vehicleID = ?");
                    freeV.setInt(1, vehicleId);
                    freeV.executeUpdate();
                }
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Refunded deposit for booking ID: " + bookingId + " (RM " + amount + ")");
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("PaymentListServlet");
    }
}