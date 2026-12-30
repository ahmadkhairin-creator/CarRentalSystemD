<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Upload Payment Receipt - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background: #f8f8f8; padding: 40px; }
        .box {
            max-width: 460px; margin: auto; background: #fff; padding: 30px;
            border-radius: 10px; border-top: 5px solid #FFD100;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        h2 { text-align: center; margin-bottom: 20px; }
        .info {
            background: #fffbe6; padding: 15px; border-radius: 6px;
            margin-bottom: 20px; font-size: 14px; line-height: 1.7;
        }
        label { display: block; margin-bottom: 6px; font-weight: bold; font-size: 14px; }
        input[type="file"] {
            width: 100%; padding: 10px; margin-bottom: 15px;
            border: 1px solid #ccc; border-radius: 6px;
        }
        .btn {
            width: 100%; padding: 12px; background: #FFD100; color: #000;
            border: none; border-radius: 6px; font-weight: bold; font-size: 16px;
            cursor: pointer;
        }
        .btn:hover { background: #e6bc00; }
    </style>
</head>
<body>
    <div class="box">
        <h2>Upload Payment Receipt</h2>
        <div class="info">
            Booking ID: <strong><%= request.getParameter("bookingId") %></strong><br>
            Payment Type: <strong><%= request.getParameter("paymentType") %></strong><br>
            Amount: <strong>RM <%= request.getParameter("amount") %></strong><br>
            Method: <strong><%= request.getParameter("paymentMethod") %></strong>
        </div>
        <form action="ProcessPaymentServlet" method="POST" enctype="multipart/form-data">
            <input type="hidden" name="bookingId" value="<%= request.getParameter("bookingId") %>">
            <input type="hidden" name="paymentType" value="<%= request.getParameter("paymentType") %>">
            <input type="hidden" name="amount" value="<%= request.getParameter("amount") %>">
            <input type="hidden" name="paymentMethod" value="<%= request.getParameter("paymentMethod") %>">

            <label>Upload Receipt Image (JPG/PNG)</label>
            <input type="file" name="receiptImage" accept="image/*" required>

            <button type="submit" class="btn">Submit Receipt</button>
        </form>
    </div>
</body>
</html>