import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "CreateBookingServlet", urlPatterns = {"/CreateBookingServlet"})
public class CreateBookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int customerId = (Integer) session.getAttribute("customerId");
        int vehicleId = Integer.parseInt(request.getParameter("vehicleId"));
        String startStr = request.getParameter("startDate");
        String endStr = request.getParameter("endDate");
        String pickupLocation = request.getParameter("pickupLocation");
        String addOns = request.getParameter("addOns");

        try {
            LocalDate start = LocalDate.parse(startStr);
            LocalDate end = LocalDate.parse(endStr);
            long days = ChronoUnit.DAYS.between(start, end);

            if (days <= 0) {
                request.setAttribute("error", "End date must be after start date.");
                request.getRequestDispatcher("booking.jsp").forward(request, response);
                return;
            }

            try (Connection conn = DB.getConnection()) {

                // 1. Server-side overlap check
                String overlapSql = "SELECT COUNT(*) FROM Booking " +
                                    "WHERE vehicleID = ? AND status NOT IN ('Cancelled', 'Completed') " +
                                    "AND NOT (endDate < ? OR startDate > ?)";
                PreparedStatement overlapStmt = conn.prepareStatement(overlapSql);
                overlapStmt.setInt(1, vehicleId);
                overlapStmt.setDate(2, Date.valueOf(start));
                overlapStmt.setDate(3, Date.valueOf(end));
                ResultSet overlapRs = overlapStmt.executeQuery();

                if (overlapRs.next() && overlapRs.getInt(1) > 0) {
                    List<String> blockedDates = new ArrayList<>();
                    PreparedStatement bStmt = conn.prepareStatement(
                        "SELECT startDate, endDate FROM Booking WHERE vehicleID = ? AND status NOT IN ('Cancelled', 'Completed')");
                    bStmt.setInt(1, vehicleId);
                    ResultSet bRs = bStmt.executeQuery();
                    while (bRs.next()) {
                        LocalDate s = bRs.getDate("startDate").toLocalDate();
                        LocalDate e = bRs.getDate("endDate").toLocalDate();
                        for (LocalDate d = s; !d.isAfter(e); d = d.plusDays(1)) {
                            blockedDates.add(d.toString());
                        }
                    }
                    request.setAttribute("vehicleId", vehicleId);
                    request.setAttribute("blockedDates", blockedDates);
                    request.setAttribute("error", "Selected dates overlap with an existing booking. Please choose another date.");
                    request.getRequestDispatcher("booking.jsp").forward(request, response);
                    return;
                }

                // 2. Get daily rate
                double dailyRate = 0;
                PreparedStatement rateStmt = conn.prepareStatement("SELECT dailyRate FROM Vehicle WHERE vehicleID = ?");
                rateStmt.setInt(1, vehicleId);
                ResultSet rateRs = rateStmt.executeQuery();
                if (rateRs.next()) dailyRate = rateRs.getDouble("dailyRate");

                // 3. Add-on cost
                double addOnPerDay = 0;
                if ("GPS".equals(addOns)) addOnPerDay = 20;
                else if ("Child Seat".equals(addOns)) addOnPerDay = 15;
                else if ("Full Insurance".equals(addOns)) addOnPerDay = 50;

                // 4. Fetch deposit percentage from Configuration table
                double depositPercent = 20.0; // fallback default
                PreparedStatement cfgStmt = conn.prepareStatement("SELECT depositPercent FROM Configuration WHERE configID = 1");
                ResultSet cfgRs = cfgStmt.executeQuery();
                if (cfgRs.next()) depositPercent = cfgRs.getDouble("depositPercent");

                double totalAmount = (dailyRate + addOnPerDay) * days;
                double depositAmount = totalAmount * (depositPercent / 100.0);

                // 5. Insert booking with Pending Deposit status
                String sql = "INSERT INTO Booking (customerID, vehicleID, startDate, endDate, pickupLocation, status, addOns, totalAmount, depositAmount, depositPaid) " +
                             "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, customerId);
                pstmt.setInt(2, vehicleId);
                pstmt.setDate(3, Date.valueOf(start));
                pstmt.setDate(4, Date.valueOf(end));
                pstmt.setString(5, pickupLocation);
                pstmt.setString(6, "Pending Deposit");
                pstmt.setString(7, addOns);
                pstmt.setDouble(8, totalAmount);
                pstmt.setDouble(9, depositAmount);
                pstmt.setBoolean(10, false);
                pstmt.executeUpdate();
            }

            response.sendRedirect("MyBookingsServlet");

        } catch (Exception e) {
            request.setAttribute("error", "Booking Error: " + e.getMessage());
            request.getRequestDispatcher("booking.jsp").forward(request, response);
        }
    }
}