<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Vehicle Management - AR Car Rental</title>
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
            padding: 9px 14px; border: none; cursor: pointer; border-radius: 5px;
            font-size: 13px; font-weight: bold; text-decoration: none;
            display: inline-block; transition: opacity 0.2s;
        }
        .btn:hover { opacity: 0.85; }
        .btn-add { background-color: #28a745; color: #fff; }
        .btn-edit { background-color: #FFD100; color: #000; }
        .btn-delete { background-color: #dc3545; color: #fff; }
        .btn-search { background-color: #000; color: #FFD100; }
        .btn-clear { background-color: #6c757d; color: #fff; }
        table {
            border-collapse: collapse; width: 100%; background: #fff;
            border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        th, td { padding: 14px 16px; text-align: left; border-bottom: 1px solid #eee; font-size: 14px; }
        th { background-color: #000; color: #FFD100; font-weight: bold; }
        tr:hover td { background-color: #fffbe6; }
        .car-img { width: 80px; height: 50px; object-fit: cover; border-radius: 4px; }
        .form-box {
            background: #fff; padding: 25px; border: 1px solid #e0e0e0;
            border-top: 5px solid #FFD100; width: 420px; margin-top: 30px;
            border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        .form-box h3 { margin-bottom: 15px; color: #000; }
        .form-box label { display: block; margin-bottom: 5px; font-weight: 600; font-size: 13px; color: #333; }
        .form-box input, .form-box select {
            width: 100%; padding: 10px; margin-bottom: 14px;
            border: 1px solid #ccc; border-radius: 5px; font-size: 14px;
        }
        .form-box input:focus, .form-box select:focus { outline: none; border-color: #FFD100; box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2); }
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
        <div class="top-bar"><h2>Vehicle Management</h2></div>
        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>
        <form method="GET" action="VehicleListServlet" class="search-bar">
            <input type="text" name="q" value="<%= request.getAttribute("q") != null ? request.getAttribute("q") : "" %>" placeholder="Search by ID, plate no, model, brand, or status...">
            <button type="submit" class="btn btn-search">Search</button>
            <a href="VehicleListServlet" class="btn btn-clear">Clear</a>
        </form>
        <table>
            <tr>
                <th>ID</th><th>Image</th><th>Brand</th><th>Model</th><th>Type</th><th>Plate No</th>
                <th>Seats</th><th>Mileage</th><th>Status</th><th>Daily Rate</th><th>Actions</th>
            </tr>
            <%
                List<String[]> vehicleList = (List<String[]>) request.getAttribute("vehicleList");
                if (vehicleList != null && !vehicleList.isEmpty()) {
                    for (String[] v : vehicleList) {
                        String brand = v.length > 8 ? v[8] : "-";
                        String carType = v.length > 9 ? v[9] : "-";
                        String imageName = v[1];
                        String imgTag = "No Image";
                        if (imageName != null && !imageName.isEmpty()) {
                            String safeImage = imageName.replace(" ", "%20");
                            imgTag = "<img src='images/" + safeImage + "' class='car-img'>";
                        }
            %>
            <tr>
                <td><%= v[0] %></td><td><%= imgTag %></td><td><%= brand %></td>
                <td><%= v[3] %></td><td><%= carType %></td><td><%= v[2] %></td>
                <td><%= v[4] %></td><td><%= v[5] %> km</td><td><%= v[6] %></td><td>RM <%= v[7] %></td>
                <td>
                    <a href="EditVehicleServlet?id=<%= v[0] %>" class="btn btn-edit">Update</a>
                    <a href="DeleteVehicleServlet?id=<%= v[0] %>" class="btn btn-delete" onclick="return confirm('Delete this vehicle?');">Delete</a>
                </td>
            </tr>
            <%      }
                } else { %>
            <tr><td colspan="11">No vehicles found.</td></tr>
            <% } %>
        </table>
        <div class="form-box">
            <h3>Add New Vehicle</h3>
            <form action="AddVehicleServlet" method="POST" enctype="multipart/form-data">
                <label>Brand:</label><input type="text" name="brand" required>
                <label>Model:</label><input type="text" name="model" required>
                <label>Car Type:</label>
                <select name="carType">
                    <option value="Sedan">Sedan</option>
                    <option value="SUV">SUV</option>
                    <option value="Hatchback">Hatchback</option>
                    <option value="MPV">MPV</option>
                </select>
                <label>Plate No:</label><input type="text" name="plateNo" required>
                <label>Number of Seats:</label><input type="number" name="noSeat" required>
                <label>Mileage (km):</label><input type="number" name="mileage" required>
                <label>Maintenance Status:</label>
                <select name="maintenanceStatus">
                    <option value="Available">Available</option>
                    <option value="Maintenance">In Maintenance</option>
                </select>
                <label>Daily Rate (RM):</label><input type="number" step="0.01" name="dailyRate" required>
                <label>Vehicle Image:</label><input type="file" name="vehicleImage" accept="image/*">
                <button type="submit" class="btn btn-add">Add Vehicle</button>
            </form>
        </div>
    </div>
</body>
</html>