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

@WebServlet(name = "VehicleListServlet", urlPatterns = {"/VehicleListServlet"})
public class VehicleListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        String keyword = (q != null) ? q.trim().toLowerCase() : "";
        boolean isNumeric = keyword.matches("\\d+");
        List<String[]> vehicleList = new ArrayList<>();

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT * FROM Vehicle";
                if (!keyword.isEmpty()) {
                    sql += " WHERE LOWER(model) LIKE ? OR LOWER(plateNo) LIKE ? OR LOWER(maintenanceStatus) LIKE ? OR LOWER(brand) LIKE ? OR LOWER(carType) LIKE ?";
                    if (isNumeric) {
                        sql += " OR vehicleID = ?";
                    }
                }
                PreparedStatement pstmt = conn.prepareStatement(sql);
                if (!keyword.isEmpty()) {
                    String like = "%" + keyword + "%";
                    pstmt.setString(1, like);
                    pstmt.setString(2, like);
                    pstmt.setString(3, like);
                    pstmt.setString(4, like);
                    pstmt.setString(5, like);
                    if (isNumeric) {
                        pstmt.setInt(6, Integer.parseInt(keyword));
                    }
                }
                ResultSet rs = pstmt.executeQuery();
                while (rs.next()) {
                    String[] v = new String[10];
                    v[0] = String.valueOf(rs.getInt("vehicleID"));
                    v[1] = rs.getString("imageName") != null ? rs.getString("imageName") : "";
                    v[2] = rs.getString("plateNo");
                    v[3] = rs.getString("model");
                    v[4] = String.valueOf(rs.getInt("noSeat"));
                    v[5] = String.valueOf(rs.getInt("mileage"));
                    v[6] = rs.getString("maintenanceStatus");
                    v[7] = String.valueOf(rs.getDouble("dailyRate"));
                    v[8] = rs.getString("brand") != null ? rs.getString("brand") : "-";
                    v[9] = rs.getString("carType") != null ? rs.getString("carType") : "-";
                    vehicleList.add(v);
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.setAttribute("vehicleList", vehicleList);
        request.setAttribute("q", q != null ? q : "");
        request.getRequestDispatcher("vehicle_list.jsp").forward(request, response);
    }
}