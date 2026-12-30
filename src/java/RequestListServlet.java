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

@WebServlet(name = "RequestListServlet", urlPatterns = {"/RequestListServlet"})
public class RequestListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<String[]> requestList = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT r.requestID, r.bookingID, c.name, r.requestType, r.newEndDate, r.reason, r.status, r.requestDate " +
                             "FROM BookingRequest r JOIN Customer c ON r.customerID = c.customerID " +
                             "ORDER BY r.requestID DESC";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] r = new String[8];
                    r[0] = String.valueOf(rs.getInt("requestID"));
                    r[1] = String.valueOf(rs.getInt("bookingID"));
                    r[2] = rs.getString("name");
                    r[3] = rs.getString("requestType");
                    r[4] = rs.getDate("newEndDate") != null ? String.valueOf(rs.getDate("newEndDate")) : "-";
                    r[5] = rs.getString("reason");
                    r[6] = rs.getString("status");
                    r[7] = String.valueOf(rs.getDate("requestDate"));
                    requestList.add(r);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("requestList", requestList);
        request.getRequestDispatcher("request_list.jsp").forward(request, response);
    }
}