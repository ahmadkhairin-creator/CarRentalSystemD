<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Payment Management - AR Car Rental</title>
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
        .btn-view { background-color: #17a2b8; color: #fff; }
        .btn-approve { background-color: #28a745; color: #fff; }
        .btn-reject { background-color: #dc3545; color: #fff; }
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
        .badge { padding: 5px 10px; border-radius: 12px; font-size: 12px; font-weight: bold; }
        .badge-pending { background: #fff3cd; color: #856404; }
        .badge-paid { background: #d4edda; color: #155724; }
        .badge-refunded { background: #cce5ff; color: #004085; }
        .badge-rejected { background: #f8d7da; color: #721c24; }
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
        <div class="top-bar"><h2>Payment Management</h2></div>
        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>
        <form method="GET" action="PaymentListServlet" class="search-bar">
            <input type="text" name="q" value="<%= request.getAttribute("q") != null ? request.getAttribute("q") : "" %>" placeholder="Search by ID, booking, customer, status...">
            <button type="submit" class="btn btn-search">Search</button>
            <a href="PaymentListServlet" class="btn btn-clear">Clear</a>
        </form>
        <table>
            <tr>
                <th>Payment ID</th><th>Booking ID</th><th>Customer</th><th>Amount (RM)</th>
                <th>Method</th><th>Type</th><th>Status</th><th>Date</th><th>Receipt</th><th>Actions</th>
            </tr>
            <%
                List<String[]> paymentList = (List<String[]>) request.getAttribute("paymentList");
                if (paymentList != null && !paymentList.isEmpty()) {
                    for (String[] p : paymentList) {
                        String status = p[6];
                        String badge = "badge-pending";
                        if ("Paid".equalsIgnoreCase(status)) badge = "badge-paid";
                        else if ("Refunded".equalsIgnoreCase(status)) badge = "badge-refunded";
                        else if ("Rejected".equalsIgnoreCase(status)) badge = "badge-rejected";

                        String receipt = p[8];
                        String receiptLink = "No Receipt";
                        if (receipt != null && !receipt.isEmpty()) {
                            String safeReceipt = receipt.replace(" ", "%20");
                            receiptLink = "<a href='receipts/" + safeReceipt + "' target='_blank' class='btn btn-view'>View</a>";
                        }
            %>
            <tr>
                <td><%= p[0] %></td><td><%= p[1] %></td><td><%= p[2] %></td>
                <td>RM <%= p[3] %></td><td><%= p[4] %></td><td><%= p[5] %></td>
                <td><span class="badge <%= badge %>"><%= status %></span></td>
                <td><%= p[7] %></td><td><%= receiptLink %></td>
                <td>
                    <%
                        if ("Pending Verification".equalsIgnoreCase(status)) {
                    %>
                        <a href="VerifyPaymentServlet?id=<%= p[0] %>&bookingId=<%= p[1] %>&type=<%= p[5] %>&action=Paid" class="btn btn-approve">Approve</a>
                        <a href="VerifyPaymentServlet?id=<%= p[0] %>&bookingId=<%= p[1] %>&type=<%= p[5] %>&action=Rejected" class="btn btn-reject" onclick="return confirm('Reject this payment?');">Reject</a>
                    <%
                        } else if ("Paid".equalsIgnoreCase(status) && "Deposit".equalsIgnoreCase(p[5])) {
                    %>
                        <a href="RefundDepositServlet?paymentId=<%= p[0] %>&bookingId=<%= p[1] %>&amount=<%= p[3] %>" class="btn btn-refund" onclick="return confirm('Refund this deposit to customer?');">Refund Deposit</a>
                    <%
                        } else {
                    %>
                        <span style="color:#999; font-size:12px;">—</span>
                    <%
                        }
                    %>
                </td>
            </tr>
            <%      }
                } else { %>
            <tr><td colspan="10">No payment records found.</td></tr>
            <% } %>
        </table>
    </div>
</body>
</html>