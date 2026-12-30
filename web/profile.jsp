<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>My Profile - AR Car Rental</title>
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
            max-width: 520px; margin: 50px auto; background: #fff;
            padding: 35px; border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            border-top: 5px solid #FFD100;
        }
        h2 { text-align: center; margin-bottom: 25px; color: #000; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 6px; font-weight: 600; color: #333; font-size: 14px; }
        input {
            width: 100%; padding: 11px; border: 1px solid #ddd;
            border-radius: 6px; font-size: 14px;
        }
        input:focus {
            outline: none; border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .btn-submit {
            width: 100%; padding: 12px; background: #FFD100; color: #000;
            border: none; border-radius: 6px; font-weight: bold; font-size: 16px;
            cursor: pointer; margin-top: 10px; transition: background 0.2s;
        }
        .btn-submit:hover { background: #e6bc00; }
        .error { background: #ffe6e6; color: #d9534f; padding: 10px; border-radius: 6px; text-align: center; margin-bottom: 15px; font-size: 14px; }
        .success { background: #e6ffe6; color: #28a745; padding: 10px; border-radius: 6px; text-align: center; margin-bottom: 15px; font-size: 14px; }
        .current-img {
            display: block; margin: 10px auto 15px auto;
            max-width: 100%; height: 150px; object-fit: cover;
            border-radius: 6px; border: 1px solid #eee;
        }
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

    <div class="container">
        <h2>My Profile</h2>

        <% if ("true".equals(request.getParameter("updated"))) { %>
            <div class="success">Profile updated successfully!</div>
        <% } %>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>

        <form action="UpdateProfileServlet" method="POST" enctype="multipart/form-data">
            <input type="hidden" name="existingImage" value="<%= request.getAttribute("licenseImage") %>">

            <div class="form-group">
                <label>Full Name</label>
                <input type="text" name="name" value="<%= request.getAttribute("name") != null ? request.getAttribute("name") : "" %>" required>
            </div>
            <div class="form-group">
                <label>IC No</label>
                <input type="text" name="icNo" value="<%= request.getAttribute("icNo") != null ? request.getAttribute("icNo") : "" %>" required>
            </div>
            <div class="form-group">
                <label>Phone No</label>
                <input type="text" name="phoneNo" value="<%= request.getAttribute("phoneNo") != null ? request.getAttribute("phoneNo") : "" %>" required>
            </div>
            <div class="form-group">
                <label>License No</label>
                <input type="text" name="licenseNo" value="<%= request.getAttribute("licenseNo") != null ? request.getAttribute("licenseNo") : "" %>" required>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="text" name="password" value="<%= request.getAttribute("password") != null ? request.getAttribute("password") : "" %>" required>
            </div>

            <%
                String currentImage = (String) request.getAttribute("licenseImage");
                if (currentImage != null && !currentImage.isEmpty()) {
                    String safeImg = currentImage.replace(" ", "%20");
            %>
                <label>Current License Photo:</label>
                <img src="licenses/<%= safeImg %>" alt="Current License Photo" class="current-img">
            <% } %>

            <div class="form-group">
                <label>Change License Photo (Optional)</label>
                <input type="file" name="licenseImage" accept="image/*">
            </div>

            <button type="submit" class="btn-submit">Save Changes</button>
        </form>
    </div>

</body>
</html>