import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "ProcessRequestServlet", urlPatterns = {"/ProcessRequestServlet"})
public class ProcessRequestServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int requestId = Integer.parseInt(request.getParameter("id"));
        String action = request.getParameter("action"); // Approved or Rejected
        String staffName = (String) request.getSession().getAttribute("staffName");

        try {
            try (Connection conn = DB.getConnection()) {

                // 1. Fetch request details
                String reqSql = "SELECT bookingID, requestType, newEndDate FROM BookingRequest WHERE requestID = ?";
                PreparedStatement reqStmt = conn.prepareStatement(reqSql);
                reqStmt.setInt(1, requestId);
                ResultSet rs = reqStmt.executeQuery();
                int bookingId = 0;
                String reqType = "";
                Date newEndDate = null;
                if (rs.next()) {
                    bookingId = rs.getInt("bookingID");
                    reqType = rs.getString("requestType");
                    newEndDate = rs.getDate("newEndDate");
                }

                // 2. Update request status
                String updReq = "UPDATE BookingRequest SET status = ? WHERE requestID = ?";
                PreparedStatement updReqStmt = conn.prepareStatement(updReq);
                updReqStmt.setString(1, action);
                updReqStmt.setInt(2, requestId);
                updReqStmt.executeUpdate();

                if ("Approved".equalsIgnoreCase(action)) {
                    if ("Cancel".equalsIgnoreCase(reqType)) {
                        // Cancel booking
                        String updBook = "UPDATE Booking SET status = 'Cancelled' WHERE bookingID = ?";
                        PreparedStatement updBookStmt = conn.prepareStatement(updBook);
                        updBookStmt.setInt(1, bookingId);
                        updBookStmt.executeUpdate();

                        // Free the vehicle
                        String vSql = "SELECT vehicleID FROM Booking WHERE bookingID = ?";
                        PreparedStatement vStmt = conn.prepareStatement(vSql);
                        vStmt.setInt(1, bookingId);
                        ResultSet vRs = vStmt.executeQuery();
                        if (vRs.next()) {
                            int vehicleId = vRs.getInt("vehicleID");
                            PreparedStatement freeV = conn.prepareStatement("UPDATE Vehicle SET maintenanceStatus = 'Available' WHERE vehicleID = ?");
                            freeV.setInt(1, vehicleId);
                            freeV.executeUpdate();
                        }
                    } else if ("Extend".equalsIgnoreCase(reqType) && newEndDate != null) {
                        // Recalculate totalAmount based on new endDate
                        String bSql = "SELECT startDate, vehicleID, addOns FROM Booking WHERE bookingID = ?";
                        PreparedStatement bStmt = conn.prepareStatement(bSql);
                        bStmt.setInt(1, bookingId);
                        ResultSet bRs = bStmt.executeQuery();
                        if (bRs.next()) {
                            Date startDate = bRs.getDate("startDate");
                            int vehicleId = bRs.getInt("vehicleID");
                            String addOns = bRs.getString("addOns");

                            long days = java.time.temporal.ChronoUnit.DAYS.between(startDate.toLocalDate(), newEndDate.toLocalDate());

                            double dailyRate = 0;
                            PreparedStatement rateStmt = conn.prepareStatement("SELECT dailyRate FROM Vehicle WHERE vehicleID = ?");
                            rateStmt.setInt(1, vehicleId);
                            ResultSet rateRs = rateStmt.executeQuery();
                            if (rateRs.next()) dailyRate = rateRs.getDouble("dailyRate");

                            double addOnPerDay = 0;
                            if ("GPS".equals(addOns)) addOnPerDay = 20;
                            else if ("Child Seat".equals(addOns)) addOnPerDay = 15;
                            else if ("Full Insurance".equals(addOns)) addOnPerDay = 50;

                            double newTotal = (dailyRate + addOnPerDay) * days;

                            // Fetch deposit percentage
                            double depositPercent = 20.0;
                            PreparedStatement cfgStmt = conn.prepareStatement("SELECT depositPercent FROM Configuration WHERE configID = 1");
                            ResultSet cfgRs = cfgStmt.executeQuery();
                            if (cfgRs.next()) depositPercent = cfgRs.getDouble("depositPercent");
                            double newDeposit = newTotal * (depositPercent / 100.0);

                            String updBook = "UPDATE Booking SET endDate = ?, totalAmount = ?, depositAmount = ? WHERE bookingID = ?";
                            PreparedStatement updBookStmt = conn.prepareStatement(updBook);
                            updBookStmt.setDate(1, newEndDate);
                            updBookStmt.setDouble(2, newTotal);
                            updBookStmt.setDouble(3, newDeposit);
                            updBookStmt.setInt(4, bookingId);
                            updBookStmt.executeUpdate();
                        }
                    }
                }

                ActivityLogUtil.log(staffName, action + " request ID: " + requestId + " (" + reqType + ") for booking ID: " + bookingId);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("RequestListServlet");
    }
}