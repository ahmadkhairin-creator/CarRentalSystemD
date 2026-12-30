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

@WebServlet(name = "InspectionListServlet", urlPatterns = {"/InspectionListServlet"})
public class InspectionListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String bookingIdStr = request.getParameter("bookingId");
        List<String[]> inspections = new ArrayList<>();

        try {
            int bookingId = Integer.parseInt(bookingIdStr);
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT inspectionID, type, odometer, fuelLevel, problems, damageFound, inspectionDate, photoName " +
                             "FROM Inspection WHERE bookingID = ? ORDER BY inspectionID DESC";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, bookingId);
                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] i = new String[8];
                    i[0] = String.valueOf(rs.getInt("inspectionID"));
                    i[1] = rs.getString("type");
                    i[2] = String.valueOf(rs.getInt("odometer"));
                    i[3] = rs.getString("fuelLevel");
                    i[4] = rs.getString("problems") != null ? rs.getString("problems") : "-";
                    i[5] = rs.getBoolean("damageFound") ? "Yes" : "No";
                    i[6] = String.valueOf(rs.getDate("inspectionDate"));
                    i[7] = rs.getString("photoName") != null ? rs.getString("photoName") : "";
                    inspections.add(i);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("inspections", inspections);
        request.setAttribute("bookingId", bookingIdStr);
        request.getRequestDispatcher("inspection_list.jsp").forward(request, response);
    }
}