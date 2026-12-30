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

@WebServlet(name = "VerifyPaymentServlet", urlPatterns = {"/VerifyPaymentServlet"})
public class VerifyPaymentServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int paymentId = Integer.parseInt(request.getParameter("id"));
        int bookingId = Integer.parseInt(request.getParameter("bookingId"));
        String type = request.getParameter("type");
        String action = request.getParameter("action");

        try {
            try (Connection conn = DB.getConnection()) {
                String paySql = "UPDATE Payment SET status = ? WHERE paymentID = ?";
                PreparedStatement payStmt = conn.prepareStatement(paySql);
                payStmt.setString(1, action);
                payStmt.setInt(2, paymentId);
                payStmt.executeUpdate();

                String bookingStatus = null;
                if ("Paid".equalsIgnoreCase(action)) {
                    if ("Deposit".equalsIgnoreCase(type)) bookingStatus = "Confirmed";
                    else if ("Final".equalsIgnoreCase(type)) bookingStatus = "Completed";
                } else if ("Rejected".equalsIgnoreCase(action)) {
                    if ("Deposit".equalsIgnoreCase(type)) bookingStatus = "Pending Deposit";
                    else if ("Final".equalsIgnoreCase(type)) bookingStatus = "Confirmed";
                }

                if (bookingStatus != null) {
                    String bookSql = "UPDATE Booking SET status = ? WHERE bookingID = ?";
                    PreparedStatement bookStmt = conn.prepareStatement(bookSql);
                    bookStmt.setString(1, bookingStatus);
                    bookStmt.setInt(2, bookingId);
                    bookStmt.executeUpdate();
                }

                if ("Paid".equalsIgnoreCase(action)) {
                    String fetchSql = "SELECT amount, paymentMethod FROM Payment WHERE paymentID = ?";
                    PreparedStatement fetchStmt = conn.prepareStatement(fetchSql);
                    fetchStmt.setInt(1, paymentId);
                    ResultSet rs = fetchStmt.executeQuery();
                    if (rs.next()) {
                        double amount = rs.getDouble("amount");
                        String method = rs.getString("paymentMethod");

                        String invSql = "INSERT INTO Invoice (bookingID, paymentID, amount, paymentMethod, status, generatedDate) VALUES (?, ?, ?, ?, ?, ?)";
                        PreparedStatement invStmt = conn.prepareStatement(invSql);
                        invStmt.setInt(1, bookingId);
                        invStmt.setInt(2, paymentId);
                        invStmt.setDouble(3, amount);
                        invStmt.setString(4, method);
                        invStmt.setString(5, "Issued");
                        invStmt.setDate(6, Date.valueOf(LocalDate.now()));
                        invStmt.executeUpdate();
                    }
                }
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, action + " payment ID: " + paymentId + " for booking ID: " + bookingId);
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("PaymentListServlet");
    }
}