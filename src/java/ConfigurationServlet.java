import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "ConfigurationServlet", urlPatterns = {"/ConfigurationServlet"})
public class ConfigurationServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "SELECT depositPercent, lateFeeRule, cancelFee FROM Configuration WHERE configID = 1";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    request.setAttribute("depositPercent", rs.getDouble("depositPercent"));
                    request.setAttribute("lateFeeRule", rs.getDouble("lateFeeRule"));
                    request.setAttribute("cancelFee", rs.getDouble("cancelFee"));
                }
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        }

        request.getRequestDispatcher("configuration.jsp").forward(request, response);
    }
}