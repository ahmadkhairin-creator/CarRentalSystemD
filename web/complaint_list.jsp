<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Complaints Management - AR Car Rental</title>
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
        .btn-resolve { background-color: #28a745; color: #fff; }
        .btn-search { background-color: #000; color: #FFD100; padding: 10px 20px; font-size: 13px; }
        .btn-clear { background-color: #6c757d; color: #fff; padding: 10px 20px; font-size: 13px; }
        table {
            border-collapse: collapse; width: 100%; background: #fff;
            border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        th, td { padding: 14px 16px; text-align: left; border-bottom: 1px solid #eee; font-size: 14px; }
        th { background-color: #000; color: #FFD100; font-weight: bold; }
        tr:hover td { background-color: #fffbe6; }
        .badge { padding: 5px 10px; border-radius: 12px; font-size: 12px; font-weight: bold; }
        .badge-open { background: #fff3cd; color: #856404; }
        .badge-resolved { background: #d4edda; color: #155724; }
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
        <div class="top-bar"><h2>Complaints Management</h2></div>
        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>
        <form method="GET" action="ComplaintListServlet" class="search-bar">
            <input type="text" name="q" value="<%= request.getAttribute("q") != null ? request.getAttribute("q") : "" %>" placeholder="Search by customer, category, description, or status...">
            <button type="submit" class="btn btn-search">Search</button>
            <a href="ComplaintListServlet" class="btn btn-clear">Clear</a>
        </form>
        <table>
            <tr><th>ID</th><th>Customer</th><th>Category</th><th>Description</th><th>Submitted</th><th>Status</th><th>Action</th></tr>
            <%
                List<String[]> complaintList = (List<String[]>) request.getAttribute("complaintList");
                if (complaintList != null && !complaintList.isEmpty()) {
                    for (String[] c : complaintList) {
                        String status = c[5];
                        String badge = "Open".equalsIgnoreCase(status) ? "badge-open" : "badge-resolved";
            %>
            <tr>
                <td><%= c[0] %></td><td><%= c[1] %></td><td><%= c[2] %></td><td><%= c[3] %></td>
                <td><%= c[4] %></td><td><span class="badge <%= badge %>"><%= status %></span></td>
                <td>
                    <% if ("Open".equalsIgnoreCase(status)) { %>
                        <a href="ResolveComplaintServlet?id=<%= c[0] %>" class="btn btn-resolve">Mark Resolved</a>
                    <% } else { %>
                        <span style="color:#999; font-size:12px;">Resolved</span>
                    <% } %>
                </td>
            </tr>
            <%      }
                } else { %>
            <tr><td colspan="7">No complaints found.</td></tr>
            <% } %>
        </table>
    </div>
</body>
</html>