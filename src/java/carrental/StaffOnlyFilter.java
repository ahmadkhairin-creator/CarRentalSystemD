package carrental;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Sends anyone who is not logged in as staff to the login page.
 * When you add a new staff page, add its address to this list.
 */
@WebFilter(filterName = "StaffOnlyFilter", urlPatterns = {
    "/StaffListServlet", "/AddStaffServlet", "/EditStaffServlet", "/DeleteStaffServlet",
    "/VehicleListServlet", "/AddVehicleServlet", "/EditVehicleServlet", "/DeleteVehicleServlet",
    "/CustomerListServlet", "/AddCustomerServlet", "/EditCustomerServlet", "/DeleteCustomerServlet",
    "/BookingListServlet", "/UpdateBookingStatusServlet",
    "/RequestListServlet", "/ProcessRequestServlet",
    "/PaymentListServlet", "/VerifyPaymentServlet", "/RefundDepositServlet",
    "/InspectionListServlet", "/SubmitInspectionServlet",
    "/ComplaintListServlet", "/ResolveComplaintServlet",
    "/ActivityLogServlet", "/ConfigurationServlet", "/UpdateConfigurationServlet",
    "/DownloadReportServlet"
})
public class StaffOnlyFilter implements Filter {

    @Override
    public void init(FilterConfig config) {
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("staffName") == null) {
            ((HttpServletResponse) res).sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        chain.doFilter(req, res);
    }

    @Override
    public void destroy() {
    }
}
