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

@WebServlet(name = "AddCustomerServlet", urlPatterns = {"/AddCustomerServlet"})
@MultipartConfig
public class AddCustomerServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String icNo = request.getParameter("icNo");
        String phoneNo = request.getParameter("phoneNo");
        String licenseNo = request.getParameter("licenseNo");
        String password = request.getParameter("password");

        // Handle driving license image upload (optional)
        Part filePart = request.getPart("licenseImage");
        String fileName = filePart != null ? filePart.getSubmittedFileName() : null;
        if (fileName != null) fileName = fileName.replace(" ", "_");

        String licenseImageName = "";
        if (fileName != null && !fileName.isEmpty()) {
            fileName = UploadUtil.save(getServletContext(), filePart, "licenses");
            licenseImageName = fileName;
        }

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "INSERT INTO Customer (name, icNo, phoneNo, licenseNo, password, email, licenseImage) VALUES (?, ?, ?, ?, ?, ?, ?)";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, name);
                pstmt.setString(2, icNo);
                pstmt.setString(3, phoneNo);
                pstmt.setString(4, licenseNo);
                pstmt.setString(5, password);
                pstmt.setString(6, icNo + "@customer.local");
                pstmt.setString(7, licenseImageName);
                pstmt.executeUpdate();
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Added new customer: " + name);
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect("CustomerListServlet");
    }
}