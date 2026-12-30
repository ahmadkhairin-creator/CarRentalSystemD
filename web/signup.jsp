<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Customer Sign Up - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background-color: #f8f8f8; color: #111; }
        .navbar { background-color: #000; padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; }
        .logo { color: #FFD100; font-size: 24px; font-weight: bold; text-decoration: none; }
        .nav-links a { color: #fff; text-decoration: none; margin-left: 20px; font-weight: 500; }
        .nav-links a:hover { color: #FFD100; }
        .container { max-width: 480px; margin: 50px auto; background: #fff; padding: 35px; border-radius: 10px; box-shadow: 0 4px 15px rgba(0,0,0,0.1); border-top: 5px solid #FFD100; }
        h2 { text-align: center; margin-bottom: 25px; color: #000; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 6px; font-weight: 600; color: #333; font-size: 14px; }
        input[type="text"], input[type="password"], input[type="email"], input[type="file"] {
            width: 100%; padding: 11px; border: 1px solid #ddd; border-radius: 6px; font-size: 14px;
        }
        input:focus { outline: none; border-color: #FFD100; box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2); }
        .btn-submit { width: 100%; padding: 12px; background-color: #FFD100; color: #000; border: none; border-radius: 6px; font-weight: bold; font-size: 16px; cursor: pointer; margin-top: 10px; transition: background 0.2s; }
        .btn-submit:hover { background-color: #e6bc00; }
        .link-login { text-align: center; margin-top: 18px; font-size: 14px; color: #666; }
        .link-login a { color: #000; font-weight: bold; text-decoration: none; }
        .link-login a:hover { color: #FFD100; }
        .error { background: #ffe6e6; color: #d9534f; padding: 10px; border-radius: 6px; text-align: center; margin-bottom: 15px; font-size: 14px; }
    </style>
</head>
<body>
    <div class="navbar">
        <a href="HomeServlet" class="logo">AR Car Rental</a>
        <div class="nav-links">
            <a href="HomeServlet">Home</a>
            <a href="login.jsp">Login</a>
        </div>
    </div>

    <div class="container">
        <h2>Create Your Account</h2>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>

        <form action="CustomerSignupServlet" method="POST" enctype="multipart/form-data">
            <div class="form-group">
                <label>Full Name</label>
                <input type="text" name="name" placeholder="Enter your full name" required>
            </div>
            <div class="form-group">
                <label>IC No</label>
                <input type="text" name="icNo" placeholder="e.g. 010101-10-1234" required>
            </div>
            <div class="form-group">
                <label>Phone No</label>
                <input type="text" name="phoneNo" placeholder="e.g. 0123456789" required>
            </div>
            <div class="form-group">
                <label>License No</label>
                <input type="text" name="licenseNo" placeholder="e.g. D1234567" required>
            </div>
            <div class="form-group">
                <label>Driving License Photo</label>
                <input type="file" name="licenseImage" accept="image/*" required>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="Create a password" required>
            </div>
            <button type="submit" class="btn-submit">Sign Up</button>
        </form>

        <div class="link-login">
            Already have an account? <a href="login.jsp">Login here</a>
        </div>
    </div>
</body>
</html>