<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Login - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background-color: #f8f8f8; color: #111; }

        /* Navbar */
        .navbar {
            background-color: #000;
            padding: 15px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .logo { color: #FFD100; font-size: 24px; font-weight: bold; text-decoration: none; }
        .nav-links a { color: #fff; text-decoration: none; margin-left: 20px; font-weight: 500; }
        .nav-links a:hover { color: #FFD100; }
        .nav-links .btn-signup {
            background-color: #FFD100;
            color: #000;
            padding: 8px 18px;
            border-radius: 6px;
            font-weight: bold;
        }
        .nav-links .btn-signup:hover { background-color: #e6bc00; }

        /* Login Card */
        .container {
            max-width: 420px;
            margin: 60px auto;
            background: #fff;
            padding: 35px;
            border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            border-top: 5px solid #FFD100;
        }
        h2 { text-align: center; margin-bottom: 25px; color: #000; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 6px; font-weight: 600; color: #333; font-size: 14px; }
        input {
            width: 100%;
            padding: 11px;
            border: 1px solid #ddd;
            border-radius: 6px;
            font-size: 14px;
        }
        input:focus {
            outline: none;
            border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .btn-submit {
            width: 100%;
            padding: 12px;
            background-color: #FFD100;
            color: #000;
            border: none;
            border-radius: 6px;
            font-weight: bold;
            font-size: 16px;
            cursor: pointer;
            margin-top: 10px;
            transition: background 0.2s;
        }
        .btn-submit:hover { background-color: #e6bc00; }

        .link-signup {
            text-align: center;
            margin-top: 18px;
            font-size: 14px;
            color: #666;
        }
        .link-signup a { color: #000; font-weight: bold; text-decoration: none; }
        .link-signup a:hover { color: #FFD100; }

        .error {
            background: #ffe6e6;
            color: #d9534f;
            padding: 10px;
            border-radius: 6px;
            text-align: center;
            margin-bottom: 15px;
            font-size: 14px;
        }
        .success {
            background: #e6ffe6;
            color: #28a745;
            padding: 10px;
            border-radius: 6px;
            text-align: center;
            margin-bottom: 15px;
            font-size: 14px;
        }
    </style>
</head>
<body>

    <!-- Navbar -->
    <div class="navbar">
        <a href="HomeServlet" class="logo">AR Car Rental</a>
        <div class="nav-links">
            <a href="HomeServlet">Home</a>
            <a href="login.jsp">Login</a>
            <a href="signup.jsp" class="btn-signup">Sign Up</a>
        </div>
    </div>

    <!-- Login Form -->
    <div class="container">
        <h2>Welcome Back</h2>

        <%-- Show success message after signup --%>
        <% if ("success".equals(request.getParameter("signup"))) { %>
            <div class="success">Account created successfully! Please log in.</div>
        <% } %>

        <%-- Show error message if login fails --%>
        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>

        <form action="LoginServlet" method="POST">
            <div class="form-group">
                <label>Username / Name</label>
                <input type="text" name="username" placeholder="Enter your username or name" required autofocus>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="Enter your password" required>
            </div>
            <button type="submit" class="btn-submit">Login</button>
        </form>

        <div class="link-signup">
            Don't have a customer account? <a href="signup.jsp">Sign Up</a>
        </div>
    </div>

</body>
</html>