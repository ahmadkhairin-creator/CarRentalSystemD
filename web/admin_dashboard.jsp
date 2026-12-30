<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("staffName") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String staffName = (String) session.getAttribute("staffName");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { display: flex; height: 100vh; background-color: #f8f8f8; color: #111; }
        .sidebar {
            width: 260px; background-color: #000; color: #fff;
            padding: 25px 20px; display: flex; flex-direction: column; overflow-y: auto;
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
        .main-content { flex-grow: 1; padding: 40px; overflow-y: auto; }
        .main-content h1 { color: #000; margin-bottom: 10px; }
        .main-content p { color: #555; font-size: 16px; }
        .welcome-banner {
            background: #FFD100; padding: 25px 30px; border-radius: 10px;
            margin-bottom: 30px; border-left: 8px solid #000;
        }
        .welcome-banner h2 { color: #000; margin-bottom: 5px; }
        .welcome-banner p { color: #222; }
        .cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 20px; }
        .card {
            background: #fff; padding: 25px; border-radius: 10px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08); text-decoration: none;
            color: #111; border-top: 5px solid #FFD100;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .card:hover { transform: translateY(-4px); box-shadow: 0 6px 18px rgba(0,0,0,0.15); }
        .card h3 { margin-bottom: 8px; color: #000; }
        .card p { font-size: 14px; color: #666; }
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
        <div class="welcome-banner">
            <h2>Welcome, <%= staffName %>!</h2>
            <p>You are logged in as Administrator. Select an option from the left menu to manage the system.</p>
        </div>
        <h1>Admin Dashboard</h1>
        <p style="margin-bottom: 25px;">Quick access to your management modules:</p>
        <div class="cards">
            <a href="StaffListServlet" class="card"><h3>Staff Management</h3><p>Add, update, or remove staff accounts and roles.</p></a>
            <a href="VehicleListServlet" class="card"><h3>Vehicle Management</h3><p>Manage car details, daily rates, and availability status.</p></a>
            <a href="CustomerListServlet" class="card"><h3>Customer Management</h3><p>View and manage registered customer details.</p></a>
            <a href="BookingListServlet" class="card"><h3>Booking Management</h3><p>View customer bookings and rental records.</p></a>
            <a href="RequestListServlet" class="card"><h3>Customer Requests</h3><p>Approve or reject cancellation and extension requests.</p></a>
            <a href="PaymentListServlet" class="card"><h3>Payment Management</h3><p>Verify payments, view receipts, and process refunds.</p></a>
            <a href="ComplaintListServlet" class="card"><h3>Customer Complaints</h3><p>View and resolve customer complaints.</p></a>
            <a href="ActivityLogServlet" class="card"><h3>Activity Log</h3><p>View records of all staff actions in the system.</p></a>
            <a href="report_dashboard.jsp" class="card"><h3>Generate Report</h3><p>Download CSV reports for bookings, payments, vehicles, and more.</p></a>
            <a href="ConfigurationServlet" class="card"><h3>System Configuration</h3><p>Update deposit %, late fee rules, and cancellation fees.</p></a>
        </div>
    </div>
</body>
</html>