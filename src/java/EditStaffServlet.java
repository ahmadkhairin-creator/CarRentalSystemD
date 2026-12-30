import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "EditStaffServlet", urlPatterns = {"/EditStaffServlet"})
public class EditStaffServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        try {
            int id = Integer.parseInt(idStr);
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT * FROM Staff WHERE staffID = ?";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, id);
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    request.setAttribute("id", id);
                    request.setAttribute("name", rs.getString("name"));
                    request.setAttribute("role", rs.getString("role"));
                    request.setAttribute("email", rs.getString("email"));
                    request.setAttribute("password", rs.getString("password"));
                    request.getRequestDispatcher("edit_staff.jsp").forward(request, response);
                    return;
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("StaffListServlet");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String name = request.getParameter("name");
        String role = request.getParameter("role");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "UPDATE Staff SET name=?, role=?, email=?, password=? WHERE staffID=?";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, name);
                pstmt.setString(2, role);
                pstmt.setString(3, email);
                pstmt.setString(4, password);
                pstmt.setInt(5, id);
                pstmt.executeUpdate();
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Updated staff ID: " + id + " (" + name + ")");
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("StaffListServlet");
    }
}