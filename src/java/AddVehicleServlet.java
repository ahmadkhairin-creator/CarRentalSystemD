import carrental.DB;
import carrental.UploadUtil;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

@WebServlet(name = "AddVehicleServlet", urlPatterns = {"/AddVehicleServlet"})
@MultipartConfig 
public class AddVehicleServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String brand = request.getParameter("brand");
        String model = request.getParameter("model");
        String carType = request.getParameter("carType");
        String plateNo = request.getParameter("plateNo");
        int noSeat = Integer.parseInt(request.getParameter("noSeat"));
        int mileage = Integer.parseInt(request.getParameter("mileage"));
        String status = request.getParameter("maintenanceStatus");
        double dailyRate = Double.parseDouble(request.getParameter("dailyRate"));

        Part filePart = request.getPart("vehicleImage");
        String fileName = filePart.getSubmittedFileName();
        if (fileName != null) fileName = fileName.replace(" ", "_");

        String imageNameToSave = "";
        if (fileName != null && !fileName.isEmpty()) {
            fileName = UploadUtil.save(getServletContext(), filePart, "images");
            imageNameToSave = fileName;
        }

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "INSERT INTO Vehicle (brand, model, carType, plateNo, noSeat, mileage, maintenanceStatus, dailyRate, imageName) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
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
                pstmt.executeUpdate();
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Added new vehicle: " + brand + " " + model + " (" + plateNo + ")");
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("VehicleListServlet");
    }
}