import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "BookVehicleServlet", urlPatterns = {"/BookVehicleServlet"})
public class BookVehicleServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String vehicleIdStr = request.getParameter("id");
        if (vehicleIdStr == null || vehicleIdStr.isEmpty()) {
            response.sendRedirect("HomeServlet");
            return;
        }

        int vehicleId = Integer.parseInt(vehicleIdStr);
        List<String> blockedDates = new ArrayList<>();
        String[] vehicle = new String[9]; // model, plate, seats, mileage, dailyRate, brand, carType, status, image

        try {
            try (Connection conn = DB.getConnection()) {

                // 1. Fetch vehicle details
                String vSql = "SELECT brand, model, carType, plateNo, noSeat, mileage, dailyRate, maintenanceStatus, imageName FROM Vehicle WHERE vehicleID = ?";
                PreparedStatement vStmt = conn.prepareStatement(vSql);
                vStmt.setInt(1, vehicleId);
                ResultSet vRs = vStmt.executeQuery();
                if (vRs.next()) {
                    vehicle[0] = vRs.getString("brand") != null ? vRs.getString("brand") : "-";
                    vehicle[1] = vRs.getString("model");
                    vehicle[2] = vRs.getString("carType") != null ? vRs.getString("carType") : "-";
                    vehicle[3] = vRs.getString("plateNo");
                    vehicle[4] = String.valueOf(vRs.getInt("noSeat"));
                    vehicle[5] = String.valueOf(vRs.getInt("mileage"));
                    vehicle[6] = String.format("%.2f", vRs.getDouble("dailyRate"));
                    vehicle[7] = vRs.getString("maintenanceStatus");
                    vehicle[8] = vRs.getString("imageName") != null ? vRs.getString("imageName") : "";
                }

                // 2. Fetch blocked dates
                String bSql = "SELECT startDate, endDate FROM Booking " +
                              "WHERE vehicleID = ? AND status NOT IN ('Cancelled', 'Completed')";
                PreparedStatement bStmt = conn.prepareStatement(bSql);
                bStmt.setInt(1, vehicleId);
                ResultSet bRs = bStmt.executeQuery();
                while (bRs.next()) {
                    LocalDate start = bRs.getDate("startDate").toLocalDate();
                    LocalDate end = bRs.getDate("endDate").toLocalDate();
                    for (LocalDate d = start; !d.isAfter(end); d = d.plusDays(1)) {
                        blockedDates.add(d.toString());
                    }
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("vehicleId", vehicleId);
        request.setAttribute("vehicle", vehicle);
        request.setAttribute("blockedDates", blockedDates);
        request.getRequestDispatcher("booking.jsp").forward(request, response);
    }
}
