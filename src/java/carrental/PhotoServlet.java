package carrental;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Shows photos: uploaded ones first, then the ones that came with the project
 * in web/images. Vehicle photos are public. Licenses, receipts and inspection
 * photos are for staff, and a customer can also see their own license.
 */
@WebServlet(name = "PhotoServlet", urlPatterns = {"/images/*", "/licenses/*", "/receipts/*", "/inspection_photos/*"})
public class PhotoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String folder = request.getServletPath().substring(1);
        String path = request.getPathInfo();
        if (path == null || path.length() < 2 || path.indexOf('/', 1) >= 0 || path.contains("\\")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        String fileName = path.substring(1);

        if (!isAllowed(request, folder, fileName)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        byte[] data = UploadUtil.load(getServletContext(), folder, fileName);
        if (data == null) {
            try (InputStream in = getServletContext().getResourceAsStream("/" + folder + "/" + fileName)) {
                if (in != null) data = UploadUtil.readAll(in);
            }
        }
        if (data == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String type = getServletContext().getMimeType(fileName.toLowerCase());
        response.setContentType(type != null && type.startsWith("image/") ? type : "image/jpeg");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Cache-Control", "images".equals(folder) ? "public, max-age=86400" : "private, no-store");
        response.setContentLength(data.length);
        response.getOutputStream().write(data);
    }

    private boolean isAllowed(HttpServletRequest request, String folder, String fileName)
            throws ServletException {
        if ("images".equals(folder)) return true;
        HttpSession session = request.getSession(false);
        if (session == null) return false;
        if (session.getAttribute("staffName") != null) return true;
        Object customerId = session.getAttribute("customerId");
        if (customerId == null || !"licenses".equals(folder)) return false;

        String sql = "SELECT licenseImage FROM Customer WHERE customerID = ?";
        try (Connection conn = DB.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, (Integer) customerId);
            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next() && fileName.equals(rs.getString("licenseImage"));
            }
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
