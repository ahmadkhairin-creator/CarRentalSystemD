<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, carrental.DB"%>
<!DOCTYPE html>
<html>
<head>
    <title>Pay Final Payment - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background: #f8f8f8; color: #111; }

        .navbar {
            background: #000; padding: 15px 40px; display: flex;
            justify-content: space-between; align-items: center;
        }
        .logo { color: #FFD100; font-size: 24px; font-weight: bold; text-decoration: none; }
        .nav-links a { color: #fff; text-decoration: none; margin-left: 20px; font-weight: 500; }
        .nav-links a:hover { color: #FFD100; }

        .container {
            max-width: 500px; margin: 50px auto; background: #fff;
            padding: 30px; border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            border-top: 5px solid #FFD100;
        }
        h2 { text-align: center; margin-bottom: 20px; color: #000; }
        .booking-info {
            background: #fffbe6; padding: 15px; border-radius: 6px;
            margin-bottom: 20px; font-size: 14px; line-height: 1.8;
        }
        .amount {
            background: #FFD100; color: #000; padding: 15px;
            border-radius: 6px; text-align: center; font-weight: bold;
            font-size: 18px; margin-bottom: 20px;
        }
        label { display: block; margin-bottom: 6px; font-weight: bold; font-size: 14px; color: #333; }
        select {
            width: 100%; padding: 10px; margin-bottom: 15px;
            border: 1px solid #ccc; border-radius: 6px; font-size: 14px;
        }
        select:focus {
            outline: none; border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .btn {
            width: 100%; padding: 12px; background: #FFD100; color: #000;
            border: none; border-radius: 6px; font-weight: bold;
            font-size: 16px; cursor: pointer;
        }
        .btn:hover { background: #e6bc00; }
    </style>
</head>
<body>

    <div class="navbar">
        <a href="HomeServlet" class="logo">AR Car Rental</a>
        <div class="nav-links">
            <a href="HomeServlet">Home</a>
            <a href="MyBookingsServlet">My Bookings</a>
            <a href="CustomerServiceServlet">Customer Service</a>
            <a href="ProfileServlet">My Profile</a>
            <a href="LogoutServlet">Logout</a>
        </div>
    </div>

    <%
        String bookingIdStr = request.getParameter("bookingId");
        int bookingId = Integer.parseInt(bookingIdStr);

        String model = "-", plateNo = "-";
        String startDate = "-", endDate = "-", pickupLocation = "-", addOns = "-";
        double totalAmount = 0, depositAmount = 0;

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DB.getConnection();
            String sql = "SELECT v.model, v.plateNo, b.startDate, b.endDate, b.pickupLocation, b.addOns, b.totalAmount, b.depositAmount " +
                         "FROM Booking b JOIN Vehicle v ON b.vehicleID = v.vehicleID WHERE b.bookingID = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, bookingId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                model = rs.getString("model");
                plateNo = rs.getString("plateNo");
                startDate = String.valueOf(rs.getDate("startDate"));
                endDate = String.valueOf(rs.getDate("endDate"));
                pickupLocation = rs.getString("pickupLocation");
                addOns = rs.getString("addOns");
                totalAmount = rs.getDouble("totalAmount");
                depositAmount = rs.getDouble("depositAmount");
            }
        } catch (Exception e) {
            request.setAttribute("error", "Database Error: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        double remaining = totalAmount - depositAmount;
    %>

    <div class="container">
        <h2>Pay Remaining Rental Amount</h2>

        <div class="booking-info">
            <strong>Booking ID:</strong> <%= bookingId %><br>
            <strong>Vehicle:</strong> <%= model %> (<%= plateNo %>)<br>
            <strong>Dates:</strong> <%= startDate %> to <%= endDate %><br>
            <strong>Pickup Location:</strong> <%= pickupLocation %><br>
            <strong>Add-Ons:</strong> <%= addOns %><br>
            <strong>Total Amount:</strong> RM <%= String.format("%.2f", totalAmount) %><br>
            <strong>Deposit Paid:</strong> RM <%= String.format("%.2f", depositAmount) %>
        </div>

        <div class="amount">
            Remaining to Pay: RM <%= String.format("%.2f", remaining) %>
        </div>

        <form action="payment_receipt.jsp" method="GET">
            <input type="hidden" name="bookingId" value="<%= bookingId %>">
            <input type="hidden" name="paymentType" value="Final">
            <input type="hidden" name="amount" value="<%= String.format("%.2f", remaining) %>">

            <label>Payment Method</label>
            <select name="paymentMethod" required>
                <option value="Credit Card">Credit Card</option>
                <option value="Bank Transfer">Bank Transfer</option>
                <option value="E-Wallet">E-Wallet</option>
            </select>

            <button type="submit" class="btn">Pay Remaining</button>
        </form>
    </div>

</body>
</html>