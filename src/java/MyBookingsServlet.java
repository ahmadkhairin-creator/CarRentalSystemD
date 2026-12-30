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

@WebServlet(name = "MyBookingsServlet", urlPatterns = {"/MyBookingsServlet"})
public class MyBookingsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int customerId = (Integer) session.getAttribute("customerId");
        List<String[]> bookingList = new ArrayList<>();
        List<String[]> requestList = new ArrayList<>();
        double depositPercent = 20.0;

        try {
            try (Connection conn = DB.getConnection()) {

                // 1. Deposit percentage
                PreparedStatement cfgStmt = conn.prepareStatement("SELECT depositPercent FROM Configuration WHERE configID = 1");
                ResultSet cfgRs = cfgStmt.executeQuery();
                if (cfgRs.next()) depositPercent = cfgRs.getDouble("depositPercent");

                // 2. Bookings
                String bSql = "SELECT b.bookingID, v.model, b.startDate, b.endDate, b.pickupLocation, b.status, b.addOns, b.totalAmount, b.depositAmount " +
                              "FROM Booking b JOIN Vehicle v ON b.vehicleID = v.vehicleID " +
                              "WHERE b.customerID = ? ORDER BY b.bookingID DESC";
                PreparedStatement bStmt = conn.prepareStatement(bSql);
                bStmt.setInt(1, customerId);
                ResultSet bRs = bStmt.executeQuery();
                while (bRs.next()) {
                    String[] b = new String[9];
                    b[0] = String.valueOf(bRs.getInt("bookingID"));
                    b[1] = bRs.getString("model");
                    b[2] = String.valueOf(bRs.getDate("startDate"));
                    b[3] = String.valueOf(bRs.getDate("endDate"));
                    b[4] = bRs.getString("pickupLocation");
                    b[5] = bRs.getString("status");
                    b[6] = bRs.getString("addOns");
                    b[7] = String.format("%.2f", bRs.getDouble("totalAmount"));
                    b[8] = String.format("%.2f", bRs.getDouble("depositAmount"));
                    bookingList.add(b);
                }

                // 3. Customer Requests
                String rSql = "SELECT r.requestID, r.bookingID, r.requestType, r.newEndDate, r.reason, r.status, r.requestDate " +
                              "FROM BookingRequest r WHERE r.customerID = ? ORDER BY r.requestID DESC";
                PreparedStatement rStmt = conn.prepareStatement(rSql);
                rStmt.setInt(1, customerId);
                ResultSet rRs = rStmt.executeQuery();
                while (rRs.next()) {
                    String[] r = new String[7];
                    r[0] = String.valueOf(rRs.getInt("requestID"));
                    r[1] = String.valueOf(rRs.getInt("bookingID"));
                    r[2] = rRs.getString("requestType");
                    r[3] = rRs.getDate("newEndDate") != null ? String.valueOf(rRs.getDate("newEndDate")) : "-";
                    r[4] = rRs.getString("reason");
                    r[5] = rRs.getString("status");
                    r[6] = String.valueOf(rRs.getDate("requestDate"));
                    requestList.add(r);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("bookingList", bookingList);
        request.setAttribute("requestList", requestList);
        request.setAttribute("depositPercent", depositPercent);
        request.getRequestDispatcher("my_bookings.jsp").forward(request, response);
    }
}