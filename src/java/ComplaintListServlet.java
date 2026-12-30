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

@WebServlet(name = "ComplaintListServlet", urlPatterns = {"/ComplaintListServlet"})
public class ComplaintListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        String keyword = (q != null) ? q.trim().toLowerCase() : "";
        boolean isNumeric = keyword.matches("\\d+");
        List<String[]> complaintList = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT c.complaintID, cu.name, c.category, c.description, c.submittedDate, c.status " +
                             "FROM Complaints c JOIN Customer cu ON c.customerID = cu.customerID";
                if (!keyword.isEmpty()) {
                    sql += " WHERE LOWER(cu.name) LIKE ? OR LOWER(c.category) LIKE ? OR LOWER(c.description) LIKE ? OR LOWER(c.status) LIKE ?";
                    if (isNumeric) {
                        sql += " OR c.complaintID = ?";
                    }
                }
                sql += " ORDER BY c.complaintID DESC";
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
                    c[0] = String.valueOf(rs.getInt("complaintID"));
                    c[1] = rs.getString("name");
                    c[2] = rs.getString("category");
                    c[3] = rs.getString("description");
                    c[4] = String.valueOf(rs.getDate("submittedDate"));
                    c[5] = rs.getString("status");
                    complaintList.add(c);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("complaintList", complaintList);
        request.setAttribute("q", q != null ? q : "");
        request.getRequestDispatcher("complaint_list.jsp").forward(request, response);
    }
}