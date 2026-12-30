import carrental.DB;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "DownloadReportServlet", urlPatterns = {"/DownloadReportServlet"})
public class DownloadReportServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String type = request.getParameter("type");
        if (type == null) {
            response.sendRedirect("report_dashboard.jsp");
            return;
        }

        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=" + type + "_report.csv");

        try (PrintWriter out = response.getWriter()) {
            try (Connection conn = DB.getConnection()) {

                switch (type.toLowerCase()) {
                    case "booking":
                        out.println("Booking ID,Customer,Vehicle,Start Date,End Date,Pickup Location,Status,Add-Ons,Total Amount");
                        PreparedStatement bStmt = conn.prepareStatement(
                            "SELECT b.bookingID, c.name, v.model, b.startDate, b.endDate, b.pickupLocation, b.status, b.addOns, b.totalAmount " +
                            "FROM Booking b JOIN Customer c ON b.customerID = c.customerID JOIN Vehicle v ON b.vehicleID = v.vehicleID ORDER BY b.bookingID DESC");
                        ResultSet bRs = bStmt.executeQuery();
                        while (bRs.next()) {
                            out.println(
                                bRs.getInt("bookingID") + "," +
                                csvEscape(bRs.getString("name")) + "," +
                                csvEscape(bRs.getString("model")) + "," +
                                bRs.getDate("startDate") + "," +
                                bRs.getDate("endDate") + "," +
                                csvEscape(bRs.getString("pickupLocation")) + "," +
                                csvEscape(bRs.getString("status")) + "," +
                                csvEscape(bRs.getString("addOns")) + "," +
                                bRs.getDouble("totalAmount")
                            );
                        }
                        break;

                    case "payment":
                        out.println("Payment ID,Booking ID,Customer,Amount,Method,Type,Status,Date,Receipt");
                        PreparedStatement pStmt = conn.prepareStatement(
                            "SELECT p.paymentID, p.bookingID, c.name, p.amount, p.paymentMethod, p.paymentType, p.status, p.paymentDate, p.receiptName " +
                            "FROM Payment p JOIN Booking b ON p.bookingID = b.bookingID JOIN Customer c ON b.customerID = c.customerID ORDER BY p.paymentID DESC");
                        ResultSet pRs = pStmt.executeQuery();
                        while (pRs.next()) {
                            out.println(
                                pRs.getInt("paymentID") + "," +
                                pRs.getInt("bookingID") + "," +
                                csvEscape(pRs.getString("name")) + "," +
                                pRs.getDouble("amount") + "," +
                                csvEscape(pRs.getString("paymentMethod")) + "," +
                                csvEscape(pRs.getString("paymentType")) + "," +
                                csvEscape(pRs.getString("status")) + "," +
                                pRs.getDate("paymentDate") + "," +
                                csvEscape(pRs.getString("receiptName"))
                            );
                        }
                        break;

                    case "vehicle":
                        out.println("Vehicle ID,Brand,Model,Type,Plate No,Seats,Mileage,Maintenance Status,Daily Rate");
                        PreparedStatement vStmt = conn.prepareStatement("SELECT * FROM Vehicle ORDER BY vehicleID");
                        ResultSet vRs = vStmt.executeQuery();
                        while (vRs.next()) {
                            out.println(
                                vRs.getInt("vehicleID") + "," +
                                csvEscape(vRs.getString("brand")) + "," +
                                csvEscape(vRs.getString("model")) + "," +
                                csvEscape(vRs.getString("carType")) + "," +
                                csvEscape(vRs.getString("plateNo")) + "," +
                                vRs.getInt("noSeat") + "," +
                                vRs.getInt("mileage") + "," +
                                csvEscape(vRs.getString("maintenanceStatus")) + "," +
                                vRs.getDouble("dailyRate")
                            );
                        }
                        break;

                    case "customer":
                        out.println("Customer ID,Name,IC No,Phone No,License No");
                        PreparedStatement cStmt = conn.prepareStatement("SELECT customerID, name, icNo, phoneNo, licenseNo FROM Customer ORDER BY customerID");
                        ResultSet cRs = cStmt.executeQuery();
                        while (cRs.next()) {
                            out.println(
                                cRs.getInt("customerID") + "," +
                                csvEscape(cRs.getString("name")) + "," +
                                csvEscape(cRs.getString("icNo")) + "," +
                                csvEscape(cRs.getString("phoneNo")) + "," +
                                csvEscape(cRs.getString("licenseNo"))
                            );
                        }
                        break;

                    case "staff":
                        out.println("Staff ID,Name,Role,Email");
                        PreparedStatement sStmt = conn.prepareStatement("SELECT staffID, name, role, email FROM Staff ORDER BY staffID");
                        ResultSet sRs = sStmt.executeQuery();
                        while (sRs.next()) {
                            out.println(
                                sRs.getInt("staffID") + "," +
                                csvEscape(sRs.getString("name")) + "," +
                                csvEscape(sRs.getString("role")) + "," +
                                csvEscape(sRs.getString("email"))
                            );
                        }
                        break;

                    default:
                        out.println("Invalid report type.");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // Helper to escape CSV values that might contain commas or quotes
    private String csvEscape(String value) {
        if (value == null) return "";
        if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
            return "\"" + value.replace("\"", "\"\"") + "\"";
        }
        return value;
    }
}