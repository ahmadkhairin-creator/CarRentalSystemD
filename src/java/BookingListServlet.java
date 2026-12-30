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

@WebServlet(name = "BookingListServlet", urlPatterns = {"/BookingListServlet"})
public class BookingListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        String keyword = (q != null) ? q.trim().toLowerCase() : "";
        boolean isNumeric = keyword.matches("\\d+");
        List<String[]> bookingList = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT b.bookingID, b.customerID, b.vehicleID, c.name AS custName, v.model AS carModel, " +
                             "b.startDate, b.endDate, b.pickupLocation, b.status, b.addOns, b.totalAmount " +
                             "FROM Booking b " +
                             "JOIN Customer c ON b.customerID = c.customerID " +
                             "JOIN Vehicle v ON b.vehicleID = v.vehicleID";
                if (!keyword.isEmpty()) {
                    sql += " WHERE LOWER(c.name) LIKE ? OR LOWER(v.model) LIKE ? OR LOWER(b.status) LIKE ? OR LOWER(b.pickupLocation) LIKE ?";
                    if (isNumeric) {
                        sql += " OR b.bookingID = ?";
                    }
                }
                sql += " ORDER BY b.bookingID DESC";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                if (!keyword.isEmpty()) {
                    String like = "%" + keyword + "%";
                    pstmt.setString(1, like);
                    pstmt.setString(2, like);
                    pstmt.setString(3, like);
                    pstmt.setString(4, like);
                    if (isNumeric) {
                        pstmt.setInt(5, Integer.parseInt(keyword));
                    }
                }
                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] b = new String[11];
                    b[0] = String.valueOf(rs.getInt("bookingID"));
                    b[1] = String.valueOf(rs.getInt("customerID"));
                    b[2] = String.valueOf(rs.getInt("vehicleID"));
                    b[3] = rs.getString("custName");
                    b[4] = rs.getString("carModel");
                    b[5] = String.valueOf(rs.getDate("startDate"));
                    b[6] = String.valueOf(rs.getDate("endDate"));
                    b[7] = rs.getString("pickupLocation");
                    b[8] = rs.getString("status");
                    b[9] = rs.getString("addOns");
                    b[10] = String.format("%.2f", rs.getDouble("totalAmount"));
                    bookingList.add(b);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("bookingList", bookingList);
        request.setAttribute("q", q != null ? q : "");
        request.getRequestDispatcher("booking_list.jsp").forward(request, response);
    }
}