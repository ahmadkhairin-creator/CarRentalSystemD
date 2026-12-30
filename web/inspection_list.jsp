<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%
    if (session.getAttribute("staffName") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Inspection History - AR Car Rental</title>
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
        h2 { color: #000; }
        table {
            border-collapse: collapse; width: 100%; background: #fff;
            border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        th, td { padding: 14px 16px; text-align: left; border-bottom: 1px solid #eee; font-size: 14px; }
        th { background: #000; color: #FFD100; }
        tr:hover td { background: #fffbe6; }
        .badge { padding: 4px 10px; border-radius: 12px; font-size: 12px; font-weight: bold; }
        .badge-before { background: #fff3cd; color: #856404; }
        .badge-after { background: #d4edda; color: #155724; }
        .badge-damage { background: #f8d7da; color: #721c24; }
        .btn-view { background: #17a2b8; color: #fff; padding: 6px 10px; border-radius: 5px; text-decoration: none; font-size: 12px; font-weight: bold; }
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
        <div class="top-bar"><h2>Inspection History (Booking #<%= request.getAttribute("bookingId") %>)</h2></div>
        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>
        <table>
            <tr><th>ID</th><th>Type</th><th>Odometer</th><th>Fuel Level</th><th>Problems</th><th>Damage Found</th><th>Date</th><th>Photo</th></tr>
            <%
                List<String[]> inspections = (List<String[]>) request.getAttribute("inspections");
                if (inspections != null && !inspections.isEmpty()) {
                    for (String[] i : inspections) {
                        String type = i[1];
                        String typeBadge = "Before".equalsIgnoreCase(type) ? "badge-before" : "badge-after";
                        String damageBadge = "Yes".equalsIgnoreCase(i[5]) ? "badge-damage" : "";
            %>
            <tr>
                <td><%= i[0] %></td>
                <td><span class="badge <%= typeBadge %>"><%= type %></span></td>
                <td><%= i[2] %> km</td><td><%= i[3] %></td><td><%= i[4] %></td>
                <td><span class="badge <%= damageBadge %>"><%= i[5] %></span></td>
                <td><%= i[6] %></td>
                <td>
                    <% if (i[7] != null && !i[7].isEmpty()) { %>
                        <a href="inspection_photos/<%= i[7].replace(" ", "%20") %>" target="_blank" class="btn-view">View Photo</a>
                    <% } else { %>
                        <span style="color:#999; font-size:12px;">No Photo</span>
                    <% } %>
                </td>
            </tr>
            <%      }
                } else { %>
            <tr><td colspan="8">No inspections recorded for this booking yet.</td></tr>
            <% } %>
        </table>
    </div>
</body>
</html>