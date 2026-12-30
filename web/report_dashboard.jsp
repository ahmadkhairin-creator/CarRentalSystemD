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
    <title>Generate Report - AR Car Rental</title>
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
        .top-bar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; }
        h2 { color: #000; }
        .subtitle { color: #555; margin-bottom: 25px; font-size: 15px; }
        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 20px; }
        .card {
            background: #fff; padding: 25px; border-radius: 10px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08); border-top: 5px solid #FFD100;
            text-decoration: none; color: #111;
            transition: transform 0.2s, box-shadow 0.2s; display: flex; flex-direction: column;
        }
        .card:hover { transform: translateY(-4px); box-shadow: 0 6px 18px rgba(0,0,0,0.15); }
        .card h3 { margin-bottom: 8px; color: #000; }
        .card p { font-size: 14px; color: #666; margin-bottom: 18px; flex-grow: 1; }
        .btn-download {
            background: #FFD100; color: #000; font-weight: bold;
            text-align: center; padding: 10px; border-radius: 6px; font-size: 14px;
        }
        .card:hover .btn-download { background: #e6bc00; }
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
        <div class="top-bar"><h2>Generate Reports</h2></div>
        <p class="subtitle">Select a report type below to download the data as a CSV file (can be opened in Excel).</p>
        <div class="grid">
            <a href="DownloadReportServlet?type=booking" class="card"><h3>Bookings Report</h3><p>All booking records with customer, vehicle, dates, and total amount.</p><div class="btn-download">Download CSV</div></a>
            <a href="DownloadReportServlet?type=payment" class="card"><h3>Payments Report</h3><p>All payment transactions including deposit, final, and refund status.</p><div class="btn-download">Download CSV</div></a>
            <a href="DownloadReportServlet?type=vehicle" class="card"><h3>Vehicles Report</h3><p>Vehicle list with brand, model, plate, mileage, status, and daily rate.</p><div class="btn-download">Download CSV</div></a>
            <a href="DownloadReportServlet?type=customer" class="card"><h3>Customers Report</h3><p>Registered customers with IC, phone, and license details.</p><div class="btn-download">Download CSV</div></a>
            <a href="DownloadReportServlet?type=staff" class="card"><h3>Staff Report</h3><p>Staff members with their roles and email addresses.</p><div class="btn-download">Download CSV</div></a>
        </div>
    </div>
</body>
</html>