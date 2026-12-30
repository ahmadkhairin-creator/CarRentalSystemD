<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Staff Management - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { display: flex; min-height: 100vh; background-color: #f8f8f8; color: #111; }

        /* Sidebar */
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

        /* Main content */
        .main-content { flex-grow: 1; padding: 30px 40px; overflow-y: auto; }
        .top-bar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; }
        h2 { color: #000; margin-top: 10px; }

        /* Search bar */
        .search-bar { display: flex; gap: 10px; margin-bottom: 20px; }
        .search-bar input {
            flex: 1; padding: 10px 14px; border: 1px solid #ccc;
            border-radius: 6px; font-size: 14px;
        }
        .search-bar input:focus { outline: none; border-color: #FFD100; box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2); }

        /* Buttons */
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

        /* Table */
        table {
            border-collapse: collapse; width: 100%; background: #fff;
            border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        th, td { padding: 14px 16px; text-align: left; border-bottom: 1px solid #eee; font-size: 14px; }
        th { background-color: #000; color: #FFD100; font-weight: bold; }
        tr:hover td { background-color: #fffbe6; }

        /* Add staff form card (bottom) */
        .form-box {
            background: #fff; padding: 25px; border: 1px solid #e0e0e0;
            border-top: 5px solid #FFD100; width: 420px; margin-top: 30px;
            border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        .form-box h3 { margin-bottom: 15px; color: #000; }
        .form-box label { display: block; margin-bottom: 5px; font-weight: 600; font-size: 13px; color: #333; }
        .form-box input {
            width: 100%; padding: 10px; margin-bottom: 14px;
            border: 1px solid #ccc; border-radius: 5px; font-size: 14px;
        }
        .form-box input:focus {
            outline: none; border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .error { background: #ffe6e6; color: #d9534f; padding: 12px; border-radius: 6px; margin-bottom: 15px; }
    </style>
</head>
<body>

    <!-- Sidebar -->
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

    <!-- Main Content -->
    <div class="main-content">
        <div class="top-bar">
            <h2>Staff Management</h2>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>

        <!-- Search + Clear -->
        <form method="GET" action="StaffListServlet" class="search-bar">
            <input type="text" name="q" value="<%= request.getAttribute("q") != null ? request.getAttribute("q") : "" %>" 
                   placeholder="Search by ID, name, role, or email...">
            <button type="submit" class="btn btn-search">Search</button>
            <a href="StaffListServlet" class="btn btn-clear">Clear</a>
        </form>

        <!-- Table -->
        <table>
            <tr>
                <th>Staff ID</th><th>Name</th><th>Role</th><th>Email</th><th>Actions</th>
            </tr>
            <%
                List<String[]> staffList = (List<String[]>) request.getAttribute("staffList");
                if (staffList != null && !staffList.isEmpty()) {
                    for (String[] s : staffList) {
            %>
            <tr>
                <td><%= s[0] %></td>
                <td><%= s[1] %></td>
                <td><%= s[2] %></td>
                <td><%= s[3] %></td>
                <td>
                    <a href="EditStaffServlet?id=<%= s[0] %>" class="btn btn-edit">Update</a>
                    <a href="DeleteStaffServlet?id=<%= s[0] %>" class="btn btn-delete" onclick="return confirm('Delete this staff?');">Delete</a>
                </td>
            </tr>
            <%
                    }
                } else {
            %>
            <tr><td colspan="5">No staff records found.</td></tr>
            <%
                }
            %>
        </table>

        <!-- Add New Staff Form -->
        <div class="form-box">
            <h3>Add New Staff</h3>
            <form action="AddStaffServlet" method="POST">
                <label>Name:</label>
                <input type="text" name="name" required>

                <label>Role:</label>
                <input type="text" name="role" placeholder="e.g. Manager, Sales, Mechanic" required>

                <label>Email:</label>
                <input type="email" name="email" required>

                <label>Password:</label>
                <input type="password" name="password" required>

                <button type="submit" class="btn btn-add">Add Staff</button>
            </form>
        </div>

    </div>

</body>
</html>