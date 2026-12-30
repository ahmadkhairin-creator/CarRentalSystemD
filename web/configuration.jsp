<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("staffName") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>System Configuration - AR Car Rental</title>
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
        h2 { color: #000; margin-bottom: 10px; }
        .note { font-size: 14px; color: #666; margin-bottom: 25px; }
        .form-box {
            max-width: 500px; background: #fff; padding: 30px;
            border-radius: 10px; border-top: 5px solid #FFD100;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        label { display: block; margin-bottom: 6px; font-weight: bold; font-size: 14px; color: #333; }
        input {
            width: 100%; padding: 10px; margin-bottom: 18px;
            border: 1px solid #ccc; border-radius: 6px; font-size: 14px;
        }
        input:focus { outline: none; border-color: #FFD100; box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2); }
        .btn {
            width: 100%; padding: 12px; background: #FFD100; color: #000;
            border: none; border-radius: 6px; font-weight: bold;
            font-size: 16px; cursor: pointer;
        }
        .btn:hover { background: #e6bc00; }
        .success { background: #e6ffe6; color: #28a745; padding: 10px; border-radius: 6px; margin-bottom: 15px; font-size: 14px; }
        .error { background: #ffe6e6; color: #d9534f; padding: 10px; border-radius: 6px; margin-bottom: 15px; }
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
        <h2>System Configuration</h2>
        <p class="note">Update system-wide settings such as deposit percentage, late fees, and cancellation fees.</p>
        <% if ("true".equals(request.getParameter("updated"))) { %>
            <div class="success">Configuration updated successfully!</div>
        <% } %>
        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>
        <div class="form-box">
            <form action="UpdateConfigurationServlet" method="POST">
                <label>Deposit Percentage (%)</label>
                <input type="number" step="0.1" name="depositPercent" 
                       value="<%= request.getAttribute("depositPercent") != null ? request.getAttribute("depositPercent") : "20.0" %>" required>
                <label>Late Fee Per Day (RM)</label>
                <input type="number" step="0.01" name="lateFeeRule" 
                       value="<%= request.getAttribute("lateFeeRule") != null ? request.getAttribute("lateFeeRule") : "50.0" %>" required>
                <label>Cancellation Fee (RM)</label>
                <input type="number" step="0.01" name="cancelFee" 
                       value="<%= request.getAttribute("cancelFee") != null ? request.getAttribute("cancelFee") : "30.0" %>" required>
                <button type="submit" class="btn">Save Configuration</button>
            </form>
        </div>
    </div>
</body>
</html>