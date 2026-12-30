<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Vehicle - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background: #f8f8f8; padding: 40px; }

        .form-box {
            background: #fff; padding: 30px; border: 1px solid #e0e0e0;
            border-top: 5px solid #FFD100; width: 480px; margin: auto;
            border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.08);
        }
        h2 { text-align: center; margin-bottom: 25px; color: #000; }
        label { display: block; margin-bottom: 5px; font-weight: 600; font-size: 13px; color: #333; }
        input, select {
            width: 100%; padding: 10px; margin-bottom: 15px;
            border: 1px solid #ccc; border-radius: 5px; font-size: 14px;
        }
        input:focus, select:focus {
            outline: none; border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .btn {
            width: 100%; padding: 12px; border: none; cursor: pointer;
            background: #FFD100; color: #000; font-weight: bold;
            border-radius: 6px; font-size: 15px; transition: background 0.2s;
        }
        .btn:hover { background: #e6bc00; }
        .back-link {
            display: block; text-align: center; margin-top: 18px;
            color: #000; text-decoration: none; font-weight: bold; font-size: 14px;
        }
        .back-link:hover { text-decoration: underline; }
        .current-img {
            display: block; margin: 10px auto 15px auto;
            max-width: 100%; height: 150px; object-fit: cover;
            border-radius: 6px; border: 1px solid #eee;
        }
    </style>
</head>
<body>
    <div class="form-box">
        <h2>Edit Vehicle</h2>
        <form action="EditVehicleServlet" method="POST" enctype="multipart/form-data">
            <input type="hidden" name="id" value="<%= request.getAttribute("id") %>">
            <input type="hidden" name="existingImage" value="<%= request.getAttribute("imageName") %>">

            <label>Brand:</label>
            <input type="text" name="brand" value="<%= request.getAttribute("brand") %>" required>

            <label>Model:</label>
            <input type="text" name="model" value="<%= request.getAttribute("model") %>" required>

            <label>Car Type:</label>
            <%
                String currentType = (String) request.getAttribute("carType");
                if (currentType == null) currentType = "";
            %>
            <select name="carType">
                <option value="Sedan" <%= "Sedan".equalsIgnoreCase(currentType) ? "selected" : "" %>>Sedan</option>
                <option value="SUV" <%= "SUV".equalsIgnoreCase(currentType) ? "selected" : "" %>>SUV</option>
                <option value="Hatchback" <%= "Hatchback".equalsIgnoreCase(currentType) ? "selected" : "" %>>Hatchback</option>
                <option value="MPV" <%= "MPV".equalsIgnoreCase(currentType) ? "selected" : "" %>>MPV</option>
            </select>

            <label>Plate No:</label>
            <input type="text" name="plateNo" value="<%= request.getAttribute("plateNo") %>" required>

            <label>Number of Seats:</label>
            <input type="number" name="noSeat" value="<%= request.getAttribute("noSeat") %>" required>

            <label>Mileage:</label>
            <input type="number" name="mileage" value="<%= request.getAttribute("mileage") %>" required>

            <label>Maintenance Status:</label>
            <%
                String currentStatus = (String) request.getAttribute("maintenanceStatus");
            %>
            <select name="maintenanceStatus">
                <option value="Available" <%= "Available".equals(currentStatus) ? "selected" : "" %>>Available</option>
                <option value="Maintenance" <%= "Maintenance".equals(currentStatus) ? "selected" : "" %>>In Maintenance</option>
            </select>

            <label>Daily Rate (RM):</label>
            <input type="number" step="0.01" name="dailyRate" value="<%= request.getAttribute("dailyRate") %>" required>

            <%
                String currentImage = (String) request.getAttribute("imageName");
                if (currentImage != null && !currentImage.isEmpty()) {
                    String safeImg = currentImage.replace(" ", "%20");
            %>
                <label>Current Image:</label>
                <img src="images/<%= safeImg %>" alt="Current Vehicle Image" class="current-img">
            <% } %>

            <label>Change Image (Optional):</label>
            <input type="file" name="vehicleImage" accept="image/*">

            <button type="submit" class="btn">Save Changes</button>
        </form>
        <a href="VehicleListServlet" class="back-link">&larr; Cancel and go back</a>
    </div>
</body>
</html>