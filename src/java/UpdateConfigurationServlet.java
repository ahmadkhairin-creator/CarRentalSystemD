import carrental.DB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "UpdateConfigurationServlet", urlPatterns = {"/UpdateConfigurationServlet"})
public class UpdateConfigurationServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        double depositPercent = Double.parseDouble(request.getParameter("depositPercent"));
        double lateFeeRule = Double.parseDouble(request.getParameter("lateFeeRule"));
        double cancelFee = Double.parseDouble(request.getParameter("cancelFee"));

        try {
            try (Connection conn = DB.getConnection()) {
                String sql = "UPDATE Configuration SET depositPercent=?, lateFeeRule=?, cancelFee=? WHERE configID=1";
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setDouble(1, depositPercent);
                pstmt.setDouble(2, lateFeeRule);
                pstmt.setDouble(3, cancelFee);
                pstmt.executeUpdate();
            }
            String staffName = (String) request.getSession().getAttribute("staffName");
            ActivityLogUtil.log(staffName, "Updated system configuration: Deposit=" + depositPercent + "%, Late Fee=RM" + lateFeeRule + ", Cancel Fee=RM" + cancelFee);
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("ConfigurationServlet?updated=true");
    }
}