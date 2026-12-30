<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Customer Requests - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { display: flex; min-height: 100vh; background: #f8f8f8; color: #111; }
        .sidebar {
            width: 260px; background: #000; color: #fff; padding: 25px 20px;
            display: flex; flex-direction: column; overflow-y: auto; flex-shrink: 0;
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
        h2 { color: #000; margin-bottom: 20px; }
        table { border-collapse: collapse; width: 100%; background: #fff; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.06); }
        th, td { padding: 14px 16px; text-align: left; border-bottom: 1px solid #eee; font-size: 14px; }
        th { background: #000; color: #FFD100; }
        tr:hover td { background: #fffbe6; }
        .badge { padding: 5px 10px; border-radius: 12px; font-size: 12px; font-weight: bold; }
        .badge-pending { background: #fff3cd; color: #856404; }
        .badge-approved { background: #d4edda; color: #155724; }
        .badge-rejected { background: #f8d7da; color: #721c24; }
        .btn { padding: 7px 12px; border: none; cursor: pointer; border-radius: 5px; font-size: 12px; font-weight: bold; text-decoration: none; display: inline-block; margin-right: 4px; }
        .btn-approve { background: #28a745; color: #fff; }
        .btn-reject { background: #dc3545; color: #fff; }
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
        <h2>Customer Requests</h2>
        <table>
            <tr>
                <th>ID</th><th>Booking</th><th>Customer</th><th>Type</th><th>New End Date</th>
                <th>Reason</th><th>Status</th><th>Date</th><th>Action</th>
            </tr>
            <%
                List<String[]> requestList = (List<String[]>) request.getAttribute("requestList");
                if (requestList != null && !requestList.isEmpty()) {
                    for (String[] r : requestList) {
                        String status = r[6];
                        String badge = "Pending".equalsIgnoreCase(status) ? "badge-pending" : 
                                       "Approved".equalsIgnoreCase(status) ? "badge-approved" : "badge-rejected";
            %>
            <tr>
                <td><%= r[0] %></td><td><%= r[1] %></td><td><%= r[2] %></td><td><%= r[3] %></td>
                <td><%= r[4] %></td><td><%= r[5] %></td>
                <td><span class="badge <%= badge %>"><%= status %></span></td>
                <td><%= r[7] %></td>
                <td>
                    <% if ("Pending".equalsIgnoreCase(status)) { %>
                        <a href="ProcessRequestServlet?id=<%= r[0] %>&action=Approved" class="btn btn-approve">Approve</a>
                        <a href="ProcessRequestServlet?id=<%= r[0] %>&action=Rejected" class="btn btn-reject" onclick="return confirm('Reject this request?');">Reject</a>
                    <% } else { %>
                        <span style="color:#999; font-size:12px;">—</span>
                    <% } %>
                </td>
            </tr>
            <%      }
                } else { %>
            <tr><td colspan="9">No requests found.</td></tr>
            <% } %>
        </table>
    </div>
</body>
</html>