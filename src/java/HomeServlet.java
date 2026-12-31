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

@WebServlet(name = "HomeServlet", urlPatterns = {"/HomeServlet"})
public class HomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        String seatsStr = request.getParameter("seats");
        String carType = request.getParameter("carType");

        String keyword = (q != null) ? q.trim().toLowerCase() : "";
        String seats = (seatsStr != null) ? seatsStr.trim() : "";
        String type = (carType != null) ? carType.trim().toLowerCase() : "";

        List<String[]> availableVehicles = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {

                StringBuilder sql = new StringBuilder(
                    "SELECT * FROM Vehicle WHERE UPPER(maintenanceStatus) = 'AVAILABLE'");
                List<Object> params = new ArrayList<>();

                if (!keyword.isEmpty()) {
                    sql.append(" AND (LOWER(model) LIKE ? OR LOWER(plateNo) LIKE ? OR LOWER(brand) LIKE ?)");
                    String like = "%" + keyword + "%";
                    params.add(like);
                    params.add(like);
                    params.add(like);
                }
                if (!seats.isEmpty()) {
                    try {
                        int seatNum = Integer.parseInt(seats);
                        sql.append(" AND noSeat = ?");
                        params.add(seatNum);
                    } catch (NumberFormatException ignored) {}
                }
                if (!type.isEmpty()) {
                    sql.append(" AND LOWER(carType) = ?");
                    params.add(type);
                }

                PreparedStatement pstmt = conn.prepareStatement(sql.toString());
                for (int i = 0; i < params.size(); i++) {
                    pstmt.setObject(i + 1, params.get(i));
                }

                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] v = new String[8];
                    v[0] = String.valueOf(rs.getInt("vehicleID"));
                    v[1] = rs.getString("imageName") != null ? rs.getString("imageName") : "";
                    v[2] = rs.getString("plateNo");
                    v[3] = rs.getString("model");
                    v[4] = String.valueOf(rs.getInt("noSeat"));
                    v[5] = String.valueOf(rs.getInt("mileage"));
                    v[6] = rs.getString("maintenanceStatus");
                    v[7] = String.format("%.2f", rs.getDouble("dailyRate"));
                    availableVehicles.add(v);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("vehicleList", availableVehicles);
        request.setAttribute("q", q != null ? q : "");
        request.setAttribute("seats", seats);
        request.setAttribute("carType", carType != null ? carType : "");
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }
}
