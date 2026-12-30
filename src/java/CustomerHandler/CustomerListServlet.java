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

@WebServlet(name = "CustomerListServlet", urlPatterns = {"/CustomerListServlet"})
public class CustomerListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        String keyword = (q != null) ? q.trim().toLowerCase() : "";
        boolean isNumeric = keyword.matches("\\d+");
        List<String[]> customerList = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT customerID, name, icNo, phoneNo, licenseNo, licenseImage FROM Customer";
                if (!keyword.isEmpty()) {
                    sql += " WHERE LOWER(name) LIKE ? OR LOWER(icNo) LIKE ? OR LOWER(phoneNo) LIKE ? OR LOWER(licenseNo) LIKE ?";
                    if (isNumeric) {
                        sql += " OR customerID = ?";
                    }
                }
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
                    String[] c = new String[6];
                    c[0] = String.valueOf(rs.getInt("customerID"));
                    c[1] = rs.getString("name");
                    c[2] = rs.getString("icNo") != null ? rs.getString("icNo") : "-";
                    c[3] = rs.getString("phoneNo") != null ? rs.getString("phoneNo") : "-";
                    c[4] = rs.getString("licenseNo") != null ? rs.getString("licenseNo") : "-";
                    c[5] = rs.getString("licenseImage") != null ? rs.getString("licenseImage") : "";
                    customerList.add(c);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("customerList", customerList);
        request.setAttribute("q", q != null ? q : "");
        request.getRequestDispatcher("customer_list.jsp").forward(request, response);
    }
}