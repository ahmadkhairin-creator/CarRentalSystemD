import carrental.DB;
import carrental.UploadUtil;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.time.LocalDate;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

@WebServlet(name = "SubmitInspectionServlet", urlPatterns = {"/SubmitInspectionServlet"})
@MultipartConfig
public class SubmitInspectionServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int bookingId = Integer.parseInt(request.getParameter("bookingId"));
        String type = request.getParameter("type");
        int odometer = Integer.parseInt(request.getParameter("odometer"));
        String fuelLevel = request.getParameter("fuelLevel");
        String problems = request.getParameter("problems");
        boolean damageFound = "true".equalsIgnoreCase(request.getParameter("damageFound"));

        Part filePart = request.getPart("photo");
        String fileName = filePart.getSubmittedFileName();
        if (fileName != null) fileName = fileName.replace(" ", "_");

        String photoNameToSave = "";
        if (fileName != null && !fileName.isEmpty()) {
            fileName = UploadUtil.save(getServletContext(), filePart, "inspection_photos");
            photoNameToSave = fileName;
        }

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "INSERT INTO Inspection (bookingID, type, odometer, fuelLevel, problems, damageFound, inspectionDate, photoName) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, bookingId);
                pstmt.setString(2, type);
                pstmt.setInt(3, odometer);
                pstmt.setString(4, fuelLevel);
                pstmt.setString(5, problems);
                pstmt.setBoolean(6, damageFound);
                pstmt.setDate(7, Date.valueOf(LocalDate.now()));
                pstmt.setString(8, photoNameToSave);
                pstmt.executeUpdate();

                if ("Before".equalsIgnoreCase(type)) {
                    PreparedStatement updStmt = conn.prepareStatement("UPDATE Booking SET status = 'Inspected Before' WHERE bookingID = ?");
                    updStmt.setInt(1, bookingId);
                    updStmt.executeUpdate();
                } else if ("After".equalsIgnoreCase(type)) {
                    String newStatus = damageFound ? "Completed - Damage Found" : "Completed - No Damage";
                    PreparedStatement updStmt = conn.prepareStatement("UPDATE Booking SET status = ? WHERE bookingID = ?");
                    updStmt.setString(1, newStatus);
                    updStmt.setInt(2, bookingId);
                    updStmt.executeUpdate();

                    if (!damageFound) {
                        int vehicleId = 0;
                        PreparedStatement vStmt = conn.prepareStatement("SELECT vehicleID FROM Booking WHERE bookingID = ?");
                        vStmt.setInt(1, bookingId);
                        java.sql.ResultSet vRs = vStmt.executeQuery();
                        if (vRs.next()) vehicleId = vRs.getInt("vehicleID");
                        if (vehicleId > 0) {
                            PreparedStatement freeV = conn.prepareStatement("UPDATE Vehicle SET maintenanceStatus = 'Available' WHERE vehicleID = ?");
                            freeV.setInt(1, vehicleId);
                            freeV.executeUpdate();
                        }
                    }
                }
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Submitted " + type + " inspection for booking ID: " + bookingId + (damageFound ? " (Damage Found)" : " (No Damage)"));
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("BookingListServlet");
    }
}