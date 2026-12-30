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

@WebServlet(name = "ActivityLogServlet", urlPatterns = {"/ActivityLogServlet"})
public class ActivityLogServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        String keyword = (q != null) ? q.trim().toLowerCase() : "";
        List<String[]> logs = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT logID, staffName, action, timestamp FROM ActivityLog";
                if (!keyword.isEmpty()) {
                    sql += " WHERE LOWER(staffName) LIKE ? OR LOWER(action) LIKE ?";
                }
                sql += " ORDER BY logID DESC";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                if (!keyword.isEmpty()) {
                    String like = "%" + keyword + "%";
                    pstmt.setString(1, like);
                    pstmt.setString(2, like);
                }
                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] log = new String[4];
                    log[0] = String.valueOf(rs.getInt("logID"));
                    log[1] = rs.getString("staffName");
                    log[2] = rs.getString("action");
                    log[3] = String.valueOf(rs.getTimestamp("timestamp"));
                    logs.add(log);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("logs", logs);
        request.setAttribute("q", q != null ? q : "");
        request.getRequestDispatcher("activity_log.jsp").forward(request, response);
    }
}