import carrental.DB;
import carrental.UploadUtil;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

@WebServlet(name = "EditVehicleServlet", urlPatterns = {"/EditVehicleServlet"})
@MultipartConfig
public class EditVehicleServlet extends HttpServlet {

    // GET: Load existing vehicle data into edit_vehicle.jsp
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        try {
            int id = Integer.parseInt(idStr);
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT * FROM Vehicle WHERE vehicleID = ?";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, id);
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    request.setAttribute("id", id);
                    request.setAttribute("brand", rs.getString("brand"));
                    request.setAttribute("model", rs.getString("model"));
                    request.setAttribute("carType", rs.getString("carType"));
                    request.setAttribute("plateNo", rs.getString("plateNo"));
                    request.setAttribute("noSeat", rs.getInt("noSeat"));
                    request.setAttribute("mileage", rs.getInt("mileage"));
                    request.setAttribute("maintenanceStatus", rs.getString("maintenanceStatus"));
                    request.setAttribute("dailyRate", rs.getDouble("dailyRate"));
                    request.setAttribute("imageName", rs.getString("imageName") != null ? rs.getString("imageName") : "");
                    request.getRequestDispatcher("edit_vehicle.jsp").forward(request, response);
                    return;
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("VehicleListServlet");
    }

    // POST: Update vehicle details + optional new image
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String brand = request.getParameter("brand");
        String model = request.getParameter("model");
        String carType = request.getParameter("carType");
        String plateNo = request.getParameter("plateNo");
        int noSeat = Integer.parseInt(request.getParameter("noSeat"));
        int mileage = Integer.parseInt(request.getParameter("mileage"));
        String status = request.getParameter("maintenanceStatus");
        double dailyRate = Double.parseDouble(request.getParameter("dailyRate"));
        String existingImage = request.getParameter("existingImage");

        String imageNameToSave = existingImage != null ? existingImage : "";

        // Handle new image upload if provided
        Part filePart = request.getPart("vehicleImage");
        String fileName = filePart != null ? filePart.getSubmittedFileName() : null;
        if (fileName != null && !fileName.isEmpty()) {
            fileName = fileName.replace(" ", "_");

            fileName = UploadUtil.save(getServletContext(), filePart, "images");

            // Optionally delete old image if different
            if (existingImage != null && !existingImage.isEmpty() && !existingImage.equals(fileName)) {
                UploadUtil.delete(getServletContext(), "images", existingImage);
            }

            imageNameToSave = fileName;
        }

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "UPDATE Vehicle SET brand=?, model=?, carType=?, plateNo=?, noSeat=?, mileage=?, maintenanceStatus=?, dailyRate=?, imageName=? WHERE vehicleID=?";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, brand);
                pstmt.setString(2, model);
                pstmt.setString(3, carType);
                pstmt.setString(4, plateNo);
                pstmt.setInt(5, noSeat);
                pstmt.setInt(6, mileage);
                pstmt.setString(7, status);
                pstmt.setDouble(8, dailyRate);
                pstmt.setString(9, imageNameToSave);
                pstmt.setInt(10, id);
                pstmt.executeUpdate();
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Updated vehicle ID: " + id + " (" + plateNo + ")");
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("VehicleListServlet");
    }
}