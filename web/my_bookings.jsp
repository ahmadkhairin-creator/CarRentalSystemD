<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>My Bookings - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background: #f8f8f8; color: #111; }

        .navbar { background: #000; padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; }
        .logo { color: #FFD100; font-size: 24px; font-weight: bold; text-decoration: none; }
        .nav-links a { color: #fff; text-decoration: none; margin-left: 20px; font-weight: 500; }
        .nav-links a:hover { color: #FFD100; }

        .container { max-width: 1200px; margin: 40px auto; padding: 0 20px; }
        h2 { margin-bottom: 20px; color: #000; }
        h3 { margin: 30px 0 15px 0; color: #000; }

        table { border-collapse: collapse; width: 100%; background: #fff; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.06); }
        th, td { padding: 14px 16px; text-align: left; border-bottom: 1px solid #eee; font-size: 14px; }
        th { background: #000; color: #FFD100; font-weight: bold; }
        tr:hover td { background: #fffbe6; }

        .badge { padding: 5px 10px; border-radius: 12px; font-size: 12px; font-weight: bold; display: inline-block; }
        .badge-pending { background: #fff3cd; color: #856404; }
        .badge-confirmed { background: #d4edda; color: #155724; }
        .badge-approved { background: #d4edda; color: #155724; }
        .badge-cancelled { background: #f8d7da; color: #721c24; }
        .badge-rejected { background: #f8d7da; color: #721c24; }
        .badge-completed { background: #e2e3e5; color: #383d41; }

        .btn { padding: 7px 12px; border: none; cursor: pointer; border-radius: 5px; font-size: 12px; font-weight: bold; text-decoration: none; display: inline-block; transition: opacity 0.2s; margin-right: 4px; margin-bottom: 4px; }
        .btn:hover { opacity: 0.85; }
        .btn-deposit { background: #FFD100; color: #000; }
        .btn-final { background: #28a745; color: #fff; }
        .btn-cancel { background: #dc3545; color: #fff; }
        .btn-extend { background: #17a2b8; color: #fff; }

        .error { background: #ffe6e6; color: #d9534f; padding: 12px; border-radius: 6px; margin-bottom: 15px; }
    </style>
</head>
<body>

    <div class="navbar">
        <a href="HomeServlet" class="logo">AR Car Rental</a>
        <div class="nav-links">
            <a href="HomeServlet">Home</a>
            <a href="MyBookingsServlet">My Bookings</a>
            <a href="CustomerServiceServlet">Customer Service</a>
            <a href="ProfileServlet">My Profile</a>
            <a href="LogoutServlet">Logout</a>
        </div>
    </div>

    <div class="container">
        <h2>My Bookings</h2>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>

        <table>
            <tr>
                <th>ID</th><th>Vehicle</th><th>Start</th><th>End</th><th>Pickup Location</th>
                <th>Add-Ons</th><th>Total (RM)</th><th>Deposit</th><th>Remaining</th>
                <th>Status</th><th>Actions</th>
            </tr>
            <%
                List<String[]> bookingList = (List<String[]>) request.getAttribute("bookingList");
                double depositPercent = (request.getAttribute("depositPercent") != null) 
                        ? (Double) request.getAttribute("depositPercent") : 20.0;

                if (bookingList != null && !bookingList.isEmpty()) {
                    for (String[] b : bookingList) {
                        String bookingId = b[0];
                        String model = b[1];
                        String start = b[2];
                        String end = b[3];
                        String pickup = b[4];
                        String status = b[5];
                        String addOns = b[6];
                        double total = Double.parseDouble(b[7]);
                        double deposit = Double.parseDouble(b[8]);
                        double remaining = total - deposit;

                        String badge = "badge-pending";
                        if ("Confirmed".equalsIgnoreCase(status) || "Approved".equalsIgnoreCase(status)) badge = "badge-confirmed";
                        else if ("Cancelled".equalsIgnoreCase(status)) badge = "badge-cancelled";
                        else if ("Completed".equalsIgnoreCase(status) || status.startsWith("Completed -")) badge = "badge-completed";
            %>
            <tr>
                <td><%= bookingId %></td>
                <td><%= model %></td>
                <td><%= start %></td>
                <td><%= end %></td>
                <td><%= pickup %></td>
                <td><%= addOns %></td>
                <td>RM <%= String.format("%.2f", total) %></td>
                <td>RM <%= String.format("%.2f", deposit) %> (<%= depositPercent %>%)</td>
                <td>RM <%= String.format("%.2f", remaining) %></td>
                <td><span class="badge <%= badge %>"><%= status %></span></td>
                <td>
                    <%
                        if ("Pending Deposit".equalsIgnoreCase(status) || "Pending".equalsIgnoreCase(status)) {
                    %>
                        <a href="pay_deposit.jsp?bookingId=<%= bookingId %>&deposit=<%= String.format("%.2f", deposit) %>" class="btn btn-deposit">Pay Deposit</a>
                        <a href="RequestFormServlet?bookingId=<%= bookingId %>&type=Cancel" class="btn btn-cancel">Request Cancel</a>
                    <%
                        } else if ("Confirmed".equalsIgnoreCase(status) || "Approved".equalsIgnoreCase(status)) {
                    %>
                        <a href="pay_final.jsp?bookingId=<%= bookingId %>&remaining=<%= String.format("%.2f", remaining) %>" class="btn btn-final">Pay Final</a>
                        <a href="RequestFormServlet?bookingId=<%= bookingId %>&type=Extend" class="btn btn-extend">Request Extend</a>
                        <a href="RequestFormServlet?bookingId=<%= bookingId %>&type=Cancel" class="btn btn-cancel">Request Cancel</a>
                    <%
                        } else if ("Completed".equalsIgnoreCase(status) || status.startsWith("Completed -")) {
                    %>
                        <span style="color:#666; font-size:12px;">Completed</span>
                    <%
                        } else {
                    %>
                        <span style="color:#999; font-size:12px;">No actions</span>
                    <%
                        }
                    %>
                </td>
            </tr>
            <%
                    }
                } else {
            %>
            <tr><td colspan="11">You have no bookings yet.</td></tr>
            <%
                }
            %>
        </table>

        <!-- My Requests section -->
        <h3>My Requests (Cancellation / Extension)</h3>
        <table>
            <tr>
                <th>Request ID</th>
                <th>Booking ID</th>
                <th>Type</th>
                <th>New End Date</th>
                <th>Reason</th>
                <th>Request Date</th>
                <th>Status</th>
            </tr>
            <%
                List<String[]> requestList = (List<String[]>) request.getAttribute("requestList");
                if (requestList != null && !requestList.isEmpty()) {
                    for (String[] r : requestList) {
                        String status = r[5];
                        String badge = "Pending".equalsIgnoreCase(status) ? "badge-pending"
                                     : "Approved".equalsIgnoreCase(status) ? "badge-approved"
                                     : "badge-rejected";
            %>
            <tr>
                <td><%= r[0] %></td>
                <td><%= r[1] %></td>
                <td><%= r[2] %></td>
                <td><%= r[3] %></td>
                <td><%= r[4] %></td>
                <td><%= r[6] %></td>
                <td><span class="badge <%= badge %>"><%= status %></span></td>
            </tr>
            <%
                    }
                } else {
            %>
            <tr><td colspan="7">You have not submitted any requests yet.</td></tr>
            <%
                }
            %>
        </table>
    </div>

</body>
</html>