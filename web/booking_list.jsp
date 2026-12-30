<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Booking Management - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { display: flex; min-height: 100vh; background-color: #f8f8f8; color: #111; }
        .sidebar {
            width: 260px; background-color: #000; color: #fff;
            padding: 25px 20px; display: flex; flex-direction: column;
            overflow-y: auto; flex-shrink: 0;
        }
        .sidebar h2 { color: #FFD100; text-align: center; margin-bottom: 30px; font-size: 22px; }
        .sidebar a {
            display: block; color: #fff; padding: 14px 16px; text-decoration: none;
            margin-bottom: 10px; background: #1a1a1a; border-radius: 6px;
            font-weight: 500; transition: background 0.2s, color 0.2s;
        }
        .sidebar a:hover { background: #FFD100; color: #000; font-weight: bold; }
        .sidebar .logout-link { margin-top: auto; background: #dc3545; text-align: center; }
        .sidebar .logout-link:hover { background: #b02a37; color: #fff; }
        .main-content { flex-grow: 1; padding: 30px 40px; overflow-y: auto; }
        .top-bar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; }
        h2 { color: #000; margin-top: 10px; }
        .search-bar { display: flex; gap: 10px; margin-bottom: 20px; }
        .search-bar input {
            flex: 1; padding: 10px 14px; border: 1px solid #ccc;
            border-radius: 6px; font-size: 14px;
        }
        .search-bar input:focus { outline: none; border-color: #FFD100; box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2); }
        .btn {
            padding: 7px 12px; border: none; cursor: pointer; border-radius: 5px;
            font-size: 12px; font-weight: bold; text-decoration: none;
            display: inline-block; margin-right: 4px; margin-bottom: 4px;
        }
        .btn-approve { background-color: #28a745; color: #fff; }
        .btn-cancel { background-color: #dc3545; color: #fff; }
        .btn-complete { background-color: #17a2b8; color: #fff; }
        .btn-view { background-color: #6c757d; color: #fff; }
        .btn-refund { background-color: #FFD100; color: #000; }
        .btn-search { background-color: #000; color: #FFD100; padding: 10px 20px; font-size: 13px; }
        .btn-clear { background-color: #6c757d; color: #fff; padding: 10px 20px; font-size: 13px; }
        table {
            border-collapse: collapse; width: 100%; background: #fff;
            border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        th, td { padding: 14px 16px; text-align: left; border-bottom: 1px solid #eee; font-size: 14px; }
        th { background-color: #000; color: #FFD100; font-weight: bold; }
        tr:hover td { background-color: #fffbe6; }
        .badge { padding: 5px 10px; border-radius: 12px; font-size: 12px; font-weight: bold; display: inline-block; }
        .badge-pending { background: #fff3cd; color: #856404; }
        .badge-approved { background: #d4edda; color: #155724; }
        .badge-cancelled { background: #f8d7da; color: #721c24; }
        .badge-completed { background: #e2e3e5; color: #383d41; }
        .badge-inspected { background: #cce5ff; color: #004085; }
        .error { background: #ffe6e6; color: #d9534f; padding: 12px; border-radius: 6px; margin-bottom: 15px; }
    </style>
</head>
<body>
    <div class="sidebar">
        <h2>AR Car Rental</h2>
        <a href="StaffListServlet">Manage Staff</a>
        <a href="VehicleListServlet">Manage Vehicles</a>
        <a href="CustomerListServlet">Manage Customers</a>
        <a href="BookingListServlet">Manage Bookings</a>
        <a href="RequestListServlet">Customer Requests</a>
        <a href="PaymentListServlet">Manage Payments</a>
        <a href="ComplaintListServlet">Manage Complaints</a>
        <a href="ActivityLogServlet">Activity Log</a>
        <a href="report_dashboard.jsp">Generate Report</a>
        <a href="ConfigurationServlet">System Configuration</a>
        <a href="LogoutServlet" class="logout-link">Logout</a>
    </div>
    <div class="main-content">
        <div class="top-bar"><h2>Booking Management</h2></div>
        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>
        <form method="GET" action="BookingListServlet" class="search-bar">
            <input type="text" name="q" value="<%= request.getAttribute("q") != null ? request.getAttribute("q") : "" %>" placeholder="Search by ID, customer, vehicle, status...">
            <button type="submit" class="btn btn-search">Search</button>
            <a href="BookingListServlet" class="btn btn-clear">Clear</a>
        </form>
        <table>
            <tr>
                <th>ID</th><th>Customer</th><th>Vehicle</th><th>Start</th><th>End</th><th>Pickup</th>
                <th>Add-Ons</th><th>Total (RM)</th><th>Status</th><th>Actions</th>
            </tr>
            <%
                List<String[]> bookingList = (List<String[]>) request.getAttribute("bookingList");
                if (bookingList != null && !bookingList.isEmpty()) {
                    for (String[] b : bookingList) {
                        String bookingId = b[0];
                        String vehicleId = b[2];
                        String status = b[8];
                        String badge = "badge-pending";
                        if ("Approved".equalsIgnoreCase(status) || "Confirmed".equalsIgnoreCase(status)) badge = "badge-approved";
                        else if ("Cancelled".equalsIgnoreCase(status)) badge = "badge-cancelled";
                        else if ("Completed".equalsIgnoreCase(status) || status.startsWith("Completed -")) badge = "badge-completed";
                        else if ("Inspected Before".equalsIgnoreCase(status)) badge = "badge-inspected";
            %>
            <tr>
                <td><%= bookingId %></td><td><%= b[3] %></td><td><%= b[4] %></td>
                <td><%= b[5] %></td><td><%= b[6] %></td><td><%= b[7] %></td>
                <td><%= b[9] %></td><td>RM <%= b[10] %></td>
                <td><span class="badge <%= badge %>"><%= status %></span></td>
                <td>
                    <%
                        if ("Pending".equalsIgnoreCase(status)) {
                    %>
                        <a href="UpdateBookingStatusServlet?id=<%= bookingId %>&vehicleId=<%= vehicleId %>&action=Approved" class="btn btn-approve">Approve</a>
                        <a href="UpdateBookingStatusServlet?id=<%= bookingId %>&vehicleId=<%= vehicleId %>&action=Cancelled" class="btn btn-cancel" onclick="return confirm('Cancel this booking?');">Cancel</a>
                    <%
                        } else if ("Approved".equalsIgnoreCase(status) || "Confirmed".equalsIgnoreCase(status)) {
                    %>
                        <a href="inspection_form.jsp?bookingId=<%= bookingId %>&type=Before" class="btn btn-approve">Inspect Before</a>
                        <a href="InspectionListServlet?bookingId=<%= bookingId %>" class="btn btn-view">History</a>
                    <%
                        } else if ("Inspected Before".equalsIgnoreCase(status)) {
                    %>
                        <a href="UpdateBookingStatusServlet?id=<%= bookingId %>&vehicleId=<%= vehicleId %>&action=Completed" class="btn btn-complete">Complete Rental</a>
                        <a href="InspectionListServlet?bookingId=<%= bookingId %>" class="btn btn-view">History</a>
                    <%
                        } else if ("Completed".equalsIgnoreCase(status)) {
                    %>
                        <a href="inspection_form.jsp?bookingId=<%= bookingId %>&type=After" class="btn btn-complete">Inspect After</a>
                        <a href="InspectionListServlet?bookingId=<%= bookingId %>" class="btn btn-view">History</a>
                    <%
                        } else if (status.startsWith("Completed - No Damage")) {
                    %>
                        <a href="InspectionListServlet?bookingId=<%= bookingId %>" class="btn btn-view">History</a>
                        <a href="PaymentListServlet" class="btn btn-refund">Refund Deposit</a>
                    <%
                        } else if (status.startsWith("Completed - Damage Found")) {
                    %>
                        <a href="InspectionListServlet?bookingId=<%= bookingId %>" class="btn btn-view">History</a>
                        <span style="color:#dc3545; font-size:12px; font-weight:bold;">Damage Reported</span>
                    <%
                        } else if ("Cancelled".equalsIgnoreCase(status)) {
                    %>
                        <span style="color:#999; font-size:12px;">Cancelled</span>
                    <%
                        } else {
                    %>
                        <a href="InspectionListServlet?bookingId=<%= bookingId %>" class="btn btn-view">History</a>
                    <%
                        }
                    %>
                </td>
            </tr>
            <%      }
                } else { %>
            <tr><td colspan="10">No bookings found.</td></tr>
            <% } %>
        </table>
    </div>
</body>
</html>