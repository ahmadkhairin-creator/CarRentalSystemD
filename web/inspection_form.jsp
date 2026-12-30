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
    <title>Vehicle Inspection - AR Car Rental</title>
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
        .form-box {
            max-width: 500px; background: #fff; padding: 30px;
            border-radius: 10px; border-top: 5px solid #FFD100;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        h2 { text-align: center; margin-bottom: 20px; color: #000; }
        .info { background: #fffbe6; padding: 15px; border-radius: 6px; margin-bottom: 20px; font-size: 14px; }
        label { display: block; margin-bottom: 6px; font-weight: bold; font-size: 14px; color: #333; }
        input, select, textarea {
            width: 100%; padding: 10px; margin-bottom: 15px;
            border: 1px solid #ccc; border-radius: 6px; font-size: 14px;
        }
        input:focus, select:focus, textarea:focus { outline: none; border-color: #FFD100; box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2); }
        .btn {
            width: 100%; padding: 12px; background: #FFD100; color: #000;
            border: none; border-radius: 6px; font-weight: bold;
            font-size: 16px; cursor: pointer;
        }
        .btn:hover { background: #e6bc00; }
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
        <div class="form-box">
            <h2><%= request.getParameter("type") %> Inspection</h2>
            <div class="info">
                Booking ID: <strong><%= request.getParameter("bookingId") %></strong><br>
                Type: <strong><%= request.getParameter("type") %></strong>
            </div>
            <form action="SubmitInspectionServlet" method="POST" enctype="multipart/form-data">
                <input type="hidden" name="bookingId" value="<%= request.getParameter("bookingId") %>">
                <input type="hidden" name="type" value="<%= request.getParameter("type") %>">
                <label>Odometer (km):</label>
                <input type="number" name="odometer" required>
                <label>Fuel Level:</label>
                <select name="fuelLevel" required>
                    <option value="Full">Full</option>
                    <option value="3/4">3/4</option>
                    <option value="Half">Half</option>
                    <option value="1/4">1/4</option>
                    <option value="Empty">Empty</option>
                </select>
                <label>Problems / Notes:</label>
                <textarea name="problems" rows="3" placeholder="Describe any visible issues..."></textarea>
                <label>Damage Found?</label>
                <select name="damageFound">
                    <option value="false">No Damage</option>
                    <option value="true">Damage Found</option>
                </select>
                <label>Photo (Optional):</label>
                <input type="file" name="photo" accept="image/*">
                <button type="submit" class="btn">Submit Inspection</button>
            </form>
        </div>
    </div>
</body>
</html>