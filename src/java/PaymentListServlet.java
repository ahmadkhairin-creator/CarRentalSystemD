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

@WebServlet(name = "PaymentListServlet", urlPatterns = {"/PaymentListServlet"})
public class PaymentListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        String keyword = (q != null) ? q.trim().toLowerCase() : "";
        boolean isNumeric = keyword.matches("\\d+");
        List<String[]> paymentList = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT p.paymentID, p.bookingID, c.name, p.amount, p.paymentMethod, p.paymentType, p.status, p.paymentDate, p.receiptName " +
                             "FROM Payment p " +
                             "JOIN Booking b ON p.bookingID = b.bookingID " +
                             "JOIN Customer c ON b.customerID = c.customerID";
                if (!keyword.isEmpty()) {
                    sql += " WHERE LOWER(c.name) LIKE ? OR LOWER(p.paymentMethod) LIKE ? OR LOWER(p.paymentType) LIKE ? OR LOWER(p.status) LIKE ?";
                    if (isNumeric) {
                        sql += " OR p.paymentID = ? OR p.bookingID = ?";
                    }
                }
                sql += " ORDER BY p.paymentID DESC";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                if (!keyword.isEmpty()) {
                    String like = "%" + keyword + "%";
                    pstmt.setString(1, like);
                    pstmt.setString(2, like);
                    pstmt.setString(3, like);
                    pstmt.setString(4, like);
                    if (isNumeric) {
                        int num = Integer.parseInt(keyword);
                        pstmt.setInt(5, num);
                        pstmt.setInt(6, num);
                    }
                }
                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] p = new String[9];
                    p[0] = String.valueOf(rs.getInt("paymentID"));
                    p[1] = String.valueOf(rs.getInt("bookingID"));
                    p[2] = rs.getString("name");
                    p[3] = String.format("%.2f", rs.getDouble("amount"));
                    p[4] = rs.getString("paymentMethod");
                    p[5] = rs.getString("paymentType");
                    p[6] = rs.getString("status");
                    p[7] = String.valueOf(rs.getDate("paymentDate"));
                    p[8] = rs.getString("receiptName") != null ? rs.getString("receiptName") : "";
                    paymentList.add(p);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("paymentList", paymentList);
        request.setAttribute("q", q != null ? q : "");
        request.getRequestDispatcher("payment_list.jsp").forward(request, response);
    }
}