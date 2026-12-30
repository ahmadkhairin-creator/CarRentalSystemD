package carrental;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;
import javax.servlet.ServletContext;
import javax.servlet.ServletException;
import javax.servlet.http.Part;

/**
 * Saves uploaded photos (vehicles, licenses, receipts, inspections).
 *
 * Online they go into the UploadedFile table, because Render's free plan
 * deletes files whenever the app restarts. On your own computer they go into
 * the project's web folder as before.
 */
public class UploadUtil {

    private static final long MAX_BYTES = 10L * 1024 * 1024;
    private static final List<String> IMAGE_TYPES =
            Arrays.asList("jpg", "jpeg", "jfif", "png", "gif", "webp", "avif", "bmp", "heic");

    /** Saves the photo and returns the file name to store in the database. */
    public static String save(ServletContext context, Part part, String folder)
            throws ServletException, IOException {
        String original = part.getSubmittedFileName().replace('\\', '/');
        original = original.substring(original.lastIndexOf('/') + 1);
        String extension = original.substring(original.lastIndexOf('.') + 1).toLowerCase();
        if (!IMAGE_TYPES.contains(extension)) {
            throw new ServletException("Only image files such as JPG or PNG can be uploaded.");
        }
        if (part.getSize() > MAX_BYTES) {
            throw new ServletException("The photo is too big. The limit is 10 MB.");
        }

        // A random prefix stops two people's "license.jpg" overwriting each other.
        String safe = original.replaceAll("[^A-Za-z0-9._-]", "_");
        if (safe.length() > 100) safe = safe.substring(safe.length() - 100);
        String fileName = UUID.randomUUID().toString().replace("-", "") + "_" + safe;

        try (InputStream in = part.getInputStream()) {
            if (DB.isOnline()) {
                String sql = "INSERT INTO UploadedFile (folder, fileName, data) VALUES (?, ?, ?)";
                try (Connection conn = DB.getConnection();
                     PreparedStatement pstmt = conn.prepareStatement(sql)) {
                    pstmt.setString(1, folder);
                    pstmt.setString(2, fileName);
                    pstmt.setBytes(3, readAll(in));
                    pstmt.executeUpdate();
                }
            } else {
                File dir = localFolder(context, folder);
                if (!dir.exists()) dir.mkdirs();
                Files.copy(in, new File(dir, fileName).toPath());
            }
        } catch (SQLException e) {
            throw new ServletException("Could not save the photo: " + e.getMessage(), e);
        }
        return fileName;
    }

    /** Returns the photo, or null if there is no such photo. */
    public static byte[] load(ServletContext context, String folder, String fileName)
            throws ServletException, IOException {
        if (DB.isOnline()) {
            String sql = "SELECT data FROM UploadedFile WHERE folder = ? AND fileName = ?";
            try (Connection conn = DB.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, folder);
                pstmt.setString(2, fileName);
                try (ResultSet rs = pstmt.executeQuery()) {
                    return rs.next() ? rs.getBytes("data") : null;
                }
            } catch (SQLException e) {
                throw new ServletException("Could not load the photo: " + e.getMessage(), e);
            }
        }
        File file = new File(localFolder(context, folder), fileName);
        return file.isFile() ? Files.readAllBytes(file.toPath()) : null;
    }

    /** Deletes a photo that has been replaced by a new one. */
    public static void delete(ServletContext context, String folder, String fileName) {
        if (fileName.contains("/") || fileName.contains("\\")) return;
        try {
            if (DB.isOnline()) {
                String sql = "DELETE FROM UploadedFile WHERE folder = ? AND fileName = ?";
                try (Connection conn = DB.getConnection();
                     PreparedStatement pstmt = conn.prepareStatement(sql)) {
                    pstmt.setString(1, folder);
                    pstmt.setString(2, fileName);
                    pstmt.executeUpdate();
                }
            } else {
                Files.deleteIfExists(new File(localFolder(context, folder), fileName).toPath());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    static byte[] readAll(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buffer = new byte[8192];
        int n;
        while ((n = in.read(buffer)) != -1) out.write(buffer, 0, n);
        return out.toByteArray();
    }

    // NetBeans runs the app from build/web, so step back to the project's own web folder.
    private static File localFolder(ServletContext context, String folder) {
        String projectPath = context.getRealPath("").replace("build" + File.separator + "web", "web");
        return new File(projectPath, folder);
    }
}
