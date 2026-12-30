<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Staff - AR Car Rental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background: #f8f8f8; padding: 40px; }

        .form-box {
            background: #fff;
            padding: 30px;
            border: 1px solid #e0e0e0;
            border-top: 5px solid #FFD100;
            width: 420px;
            margin: auto;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.08);
        }
        h2 { text-align: center; margin-bottom: 25px; color: #000; }
        label { display: block; margin-bottom: 5px; font-weight: 600; font-size: 13px; color: #333; }
        input {
            width: 100%;
            padding: 10px;
            margin-bottom: 15px;
            border: 1px solid #ccc;
            border-radius: 5px;
            font-size: 14px;
        }
        input:focus {
            outline: none;
            border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .btn {
            width: 100%;
            padding: 12px;
            border: none;
            cursor: pointer;
            background: #FFD100;
            color: #000;
            font-weight: bold;
            border-radius: 6px;
            font-size: 15px;
            transition: background 0.2s;
        }
        .btn:hover { background: #e6bc00; }
        .back-link {
            display: block;
            text-align: center;
            margin-top: 18px;
            color: #000;
            text-decoration: none;
            font-weight: bold;
            font-size: 14px;
        }
        .back-link:hover { text-decoration: underline; }
    </style>
</head>
<body>
    <div class="form-box">
        <h2>Edit Staff</h2>
        <form action="EditStaffServlet" method="POST">
            <input type="hidden" name="id" value="<%= request.getAttribute("id") %>">

            <label>Name:</label>
            <input type="text" name="name" value="<%= request.getAttribute("name") %>" required>

            <label>Role:</label>
            <input type="text" name="role" value="<%= request.getAttribute("role") %>" required>

            <label>Email:</label>
            <input type="email" name="email" value="<%= request.getAttribute("email") %>" required>

            <label>Password:</label>
            <input type="text" name="password" value="<%= request.getAttribute("password") %>" required>

            <button type="submit" class="btn">Save Changes</button>
        </form>
        <a href="StaffListServlet" class="back-link">&larr; Cancel and go back</a>
    </div>
</body>
</html>