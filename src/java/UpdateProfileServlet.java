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
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet(name = "UpdateProfileServlet", urlPatterns = {"/UpdateProfileServlet"})
@MultipartConfig
public class UpdateProfileServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("customerId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int customerId = (Integer) session.getAttribute("customerId");
        String name = request.getParameter("name");
        String icNo = request.getParameter("icNo");
        String phoneNo = request.getParameter("phoneNo");
        String licenseNo = request.getParameter("licenseNo");
        String password = request.getParameter("password");
        String existingImage = request.getParameter("existingImage");

        String imageNameToSave = existingImage != null ? existingImage : "";

        // Optional new image upload
        Part filePart = request.getPart("licenseImage");
        String fileName = filePart != null ? filePart.getSubmittedFileName() : null;
        if (fileName != null && !fileName.isEmpty()) {
            fileName = fileName.replace(" ", "_");

            fileName = UploadUtil.save(getServletContext(), filePart, "licenses");

            // Delete old image if different
            if (existingImage != null && !existingImage.isEmpty() && !existingImage.equals(fileName)) {
                UploadUtil.delete(getServletContext(), "licenses", existingImage);
            }

            imageNameToSave = fileName;
        }

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "UPDATE Customer SET name=?, icNo=?, phoneNo=?, licenseNo=?, password=?, licenseImage=? WHERE customerID=?";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, name);
                pstmt.setString(2, icNo);
                pstmt.setString(3, phoneNo);
                pstmt.setString(4, licenseNo);
                pstmt.setString(5, password);
                pstmt.setString(6, imageNameToSave);
                pstmt.setInt(7, customerId);
                pstmt.executeUpdate();
            }

            session.setAttribute("customerName", name);
            response.sendRedirect("ProfileServlet?updated=true");

        } catch (Exception e) {
            request.setAttribute("error", "Update failed: " + e.getMessage());
            request.getRequestDispatcher("profile.jsp").forward(request, response);
        }
    }
}