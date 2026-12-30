<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Request - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background: #f8f8f8; padding: 40px; }
        .box {
            max-width: 500px; margin: auto; background: #fff; padding: 30px;
            border-radius: 10px; border-top: 5px solid #FFD100;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        h2 { text-align: center; margin-bottom: 20px; color: #000; }
        .info {
            background: #fffbe6; padding: 15px; border-radius: 6px;
            margin-bottom: 20px; font-size: 14px; line-height: 1.8;
        }
        label { display: block; margin-bottom: 6px; font-weight: bold; font-size: 14px; }
        input, textarea {
            width: 100%; padding: 10px; margin-bottom: 15px;
            border: 1px solid #ccc; border-radius: 6px; font-size: 14px;
        }
        input:focus, textarea:focus {
            outline: none; border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .btn {
            width: 100%; padding: 12px; background: #FFD100; color: #000;
            border: none; border-radius: 6px; font-weight: bold;
            font-size: 16px; cursor: pointer;
        }
        .btn:hover { background: #e6bc00; }
        .back-link { display: block; text-align: center; margin-top: 18px; color: #000; text-decoration: none; font-weight: bold; font-size: 14px; }
    </style>
</head>
<body>
    <div class="box">
        <h2><%= request.getAttribute("type") %> Request</h2>
        <div class="info">
            <strong>Booking ID:</strong> <%= request.getAttribute("bookingId") %><br>
            <strong>Vehicle:</strong> <%= request.getAttribute("model") %> (<%= request.getAttribute("plateNo") %>)<br>
            <strong>Current Dates:</strong> <%= request.getAttribute("startDate") %> to <%= request.getAttribute("endDate") %><br>
            <strong>Status:</strong> <%= request.getAttribute("status") %><br>
            <strong>Total Amount:</strong> RM <%= String.format("%.2f", (Double) request.getAttribute("totalAmount")) %>
        </div>

        <form action="SubmitRequestServlet" method="POST">
            <input type="hidden" name="bookingId" value="<%= request.getAttribute("bookingId") %>">
            <input type="hidden" name="type" value="<%= request.getAttribute("type") %>">

            <% if ("Extend".equalsIgnoreCase((String) request.getAttribute("type"))) { %>
                <label>New End Date:</label>
                <input type="date" name="newEndDate" required>
            <% } %>

            <label>Reason:</label>
            <textarea name="reason" rows="3" placeholder="Explain your request..." required></textarea>

            <button type="submit" class="btn">Submit Request</button>
        </form>
        <a href="MyBookingsServlet" class="back-link">&larr; Cancel and go back</a>
    </div>
</body>
</html>