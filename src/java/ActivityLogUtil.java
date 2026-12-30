import carrental.DB;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.Timestamp;
import java.time.LocalDateTime;

public class ActivityLogUtil {

    public static void log(String staffName, String action) {
        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "INSERT INTO ActivityLog (staffName, action, timestamp) VALUES (?, ?, ?)";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, staffName != null ? staffName : "Unknown");
                pstmt.setString(2, action);
                pstmt.setTimestamp(3, Timestamp.valueOf(LocalDateTime.now()));
                pstmt.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}