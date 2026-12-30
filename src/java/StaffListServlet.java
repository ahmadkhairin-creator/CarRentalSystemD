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

@WebServlet(name = "StaffListServlet", urlPatterns = {"/StaffListServlet"})
public class StaffListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        String keyword = (q != null) ? q.trim().toLowerCase() : "";
        boolean isNumeric = keyword.matches("\\d+");
        List<String[]> staffList = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT staffID, name, role, email FROM Staff";
                if (!keyword.isEmpty()) {
                    sql += " WHERE LOWER(name) LIKE ? OR LOWER(role) LIKE ? OR LOWER(email) LIKE ?";
                    if (isNumeric) {
                        sql += " OR staffID = ?";
                    }
                }
                PreparedStatement pstmt = conn.prepareStatement(sql);
                if (!keyword.isEmpty()) {
                    String like = "%" + keyword + "%";
                    pstmt.setString(1, like);
                    pstmt.setString(2, like);
                    pstmt.setString(3, like);
                    if (isNumeric) {
                        pstmt.setInt(4, Integer.parseInt(keyword));
                    }
                }
                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] s = new String[4];
                    s[0] = String.valueOf(rs.getInt("staffID"));
                    s[1] = rs.getString("name");
                    s[2] = rs.getString("role");
                    s[3] = rs.getString("email");
                    staffList.add(s);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("staffList", staffList);
        request.setAttribute("q", q != null ? q : "");
        request.getRequestDispatcher("staff_list.jsp").forward(request, response);
    }
}