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

@WebServlet(name = "EditCustomerServlet", urlPatterns = {"/EditCustomerServlet"})
@MultipartConfig
public class EditCustomerServlet extends HttpServlet {

    // GET: Load customer details + existing license image into edit_customer.jsp
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        try {
            int id = Integer.parseInt(idStr);
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT * FROM Customer WHERE customerID = ?";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setInt(1, id);
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    request.setAttribute("id", id);
                    request.setAttribute("name", rs.getString("name"));
                    request.setAttribute("icNo", rs.getString("icNo"));
                    request.setAttribute("phoneNo", rs.getString("phoneNo"));
                    request.setAttribute("licenseNo", rs.getString("licenseNo"));
                    request.setAttribute("password", rs.getString("password"));
                    request.setAttribute("licenseImage", rs.getString("licenseImage") != null ? rs.getString("licenseImage") : "");
                    request.getRequestDispatcher("edit_customer.jsp").forward(request, response);
                    return;
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("CustomerListServlet");
    }

    // POST: Save updated customer details + optional new license image
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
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
                pstmt.setInt(7, id);
                pstmt.executeUpdate();
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Updated customer ID: " + id + " (" + name + ")");
        } catch (Exception e) { e.printStackTrace(); }
        response.sendRedirect("CustomerListServlet");
    }
}