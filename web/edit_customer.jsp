<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Customer - AR Car Rental</title>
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
        input {
            width: 100%; padding: 10px; margin-bottom: 15px;
            border: 1px solid #ccc; border-radius: 5px; font-size: 14px;
        }
        input:focus {
            outline: none; border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .btn {
            width: 100%; padding: 12px; border: none; cursor: pointer;
            background: #FFD100; color: #000; font-weight: bold;
            border-radius: 6px; font-size: 15px;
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
        <h2>Edit Customer</h2>
        <form action="EditCustomerServlet" method="POST" enctype="multipart/form-data">
            <input type="hidden" name="id" value="<%= request.getAttribute("id") %>">
            <input type="hidden" name="existingImage" value="<%= request.getAttribute("licenseImage") %>">

            <label>Name:</label>
            <input type="text" name="name" value="<%= request.getAttribute("name") %>" required>

            <label>IC No:</label>
            <input type="text" name="icNo" value="<%= request.getAttribute("icNo") %>" required>

            <label>Phone No:</label>
            <input type="text" name="phoneNo" value="<%= request.getAttribute("phoneNo") %>" required>

            <label>License No:</label>
            <input type="text" name="licenseNo" value="<%= request.getAttribute("licenseNo") %>" required>

            <label>Password:</label>
            <input type="text" name="password" value="<%= request.getAttribute("password") %>" required>

            <%
                String currentImage = (String) request.getAttribute("licenseImage");
                if (currentImage != null && !currentImage.isEmpty()) {
                    String safeImg = currentImage.replace(" ", "%20");
            %>
                <label>Current License Photo:</label>
                <img src="licenses/<%= safeImg %>" alt="Current License Photo" class="current-img">
            <% } %>

            <label>Change License Photo (Optional):</label>
            <input type="file" name="licenseImage" accept="image/*">

            <button type="submit" class="btn">Save Changes</button>
        </form>
        <a href="CustomerListServlet" class="back-link">&larr; Cancel and go back</a>
    </div>
</body>
</html>