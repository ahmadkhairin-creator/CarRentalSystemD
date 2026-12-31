<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%
    // Opening the site's main address lands here first, so load the vehicles.
    if (request.getAttribute("vehicleList") == null) {
        response.sendRedirect("HomeServlet");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>AR Car Rental - Find Your Perfect Ride</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background-color: #f8f8f8; color: #111; }

        .navbar {
            background-color: #000; padding: 15px 40px; display: flex;
            justify-content: space-between; align-items: center;
            position: sticky; top: 0; z-index: 100;
        }
        .logo { color: #FFD100; font-size: 24px; font-weight: bold; text-decoration: none; }
        .nav-links a { color: #fff; text-decoration: none; margin-left: 20px; font-weight: 500; transition: color 0.2s; }
        .nav-links a:hover { color: #FFD100; }
        .nav-links .btn-signup {
            background-color: #FFD100; color: #000; padding: 8px 18px;
            border-radius: 6px; font-weight: bold;
        }
        .nav-links .btn-signup:hover { background-color: #e6bc00; }
        .nav-links span { color: #FFD100; margin-left: 20px; font-weight: bold; }

        .hero { background-color: #FFD100; padding: 50px 40px; text-align: center; color: #000; }
        .hero h1 { font-size: 36px; margin-bottom: 10px; }
        .hero p { font-size: 18px; color: #333; margin-bottom: 20px; }

        .search-box {
            max-width: 1100px; margin: 30px auto 10px auto; padding: 0 20px;
        }
        .search-form {
            display: flex; gap: 12px; flex-wrap: wrap;
            background: #fff; padding: 18px 20px; border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.08); border-top: 4px solid #FFD100;
        }
        .search-form input, .search-form select {
            flex: 1; min-width: 160px; padding: 10px 12px;
            border: 1px solid #ccc; border-radius: 6px; font-size: 14px;
        }
        .search-form input:focus, .search-form select:focus {
            outline: none; border-color: #FFD100; box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .search-form button {
            padding: 10px 22px; background: #FFD100; color: #000;
            font-weight: bold; border: none; border-radius: 6px;
            cursor: pointer; font-size: 14px;
        }
        .search-form button:hover { background: #e6bc00; }

        .container { max-width: 1200px; margin: 30px auto; padding: 0 20px; }
        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 25px; }
        .card {
            background: #fff; border-radius: 8px; overflow: hidden;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
            transition: transform 0.2s, box-shadow 0.2s;
            display: flex; flex-direction: column;
        }
        .card:hover { transform: translateY(-5px); box-shadow: 0 6px 16px rgba(0,0,0,0.15); }
        .card-img { width: 100%; height: 180px; object-fit: cover; background-color: #eee; }
        .card-body { padding: 20px; flex-grow: 1; display: flex; flex-direction: column; }
        .card-title { font-size: 20px; font-weight: bold; margin-bottom: 5px; }
        .card-plate { font-size: 13px; color: #777; margin-bottom: 10px; }
        .card-details { font-size: 14px; color: #444; margin-bottom: 15px; line-height: 1.6; }
        .card-price { font-size: 22px; font-weight: bold; color: #000; margin-bottom: 15px; }
        .card-price span { font-size: 14px; font-weight: normal; color: #666; }
        .btn-book {
            background-color: #FFD100; color: #000; font-weight: bold;
            text-align: center; padding: 12px; border-radius: 6px;
            text-decoration: none; display: block;
            transition: background 0.2s; border: 1px solid #e6bc00;
        }
        .btn-book:hover { background-color: #e6bc00; }
    </style>
</head>
<body>

    <div class="navbar">
        <a href="HomeServlet" class="logo">AR Car Rental</a>
        <div class="nav-links">
            <a href="HomeServlet">Home</a>
            <%
                String customerName = (String) session.getAttribute("customerName");
                if (customerName != null) {
            %>
                <span>Hi, <%= customerName %></span>
                <a href="MyBookingsServlet">My Bookings</a>
                <a href="CustomerServiceServlet">Customer Service</a>
                <a href="ProfileServlet">My Profile</a>
                <a href="LogoutServlet">Logout</a>
            <%
                } else {
            %>
                <a href="login.jsp">Login</a>
                <a href="signup.jsp" class="btn-signup">Sign Up</a>
            <%
                }
            %>
        </div>
    </div>

    <div class="hero">
        <h1>Drive Your Dream Vehicle Today</h1>
        <p>Browse our available vehicles and book instantly.</p>
    </div>

    <div class="search-box">
        <form method="GET" action="HomeServlet" class="search-form">
            <input type="text" name="q" 
                   value="<%= request.getAttribute("q") != null ? request.getAttribute("q") : "" %>" 
                   placeholder="Search by brand, model, plate...">
            <select name="seats">
                <option value="">Any Seats</option>
                <option value="2" <%= "2".equals(request.getAttribute("seats")) ? "selected" : "" %>>2 Seats</option>
                <option value="4" <%= "4".equals(request.getAttribute("seats")) ? "selected" : "" %>>4 Seats</option>
                <option value="5" <%= "5".equals(request.getAttribute("seats")) ? "selected" : "" %>>5 Seats</option>
                <option value="7" <%= "7".equals(request.getAttribute("seats")) ? "selected" : "" %>>7 Seats</option>
            </select>
            <select name="carType">
                <option value="">Any Type</option>
                <option value="sedan" <%= "sedan".equals(request.getAttribute("carType")) ? "selected" : "" %>>Sedan</option>
                <option value="suv" <%= "suv".equals(request.getAttribute("carType")) ? "selected" : "" %>>SUV</option>
                <option value="hatchback" <%= "hatchback".equals(request.getAttribute("carType")) ? "selected" : "" %>>Hatchback</option>
                <option value="mpv" <%= "mpv".equals(request.getAttribute("carType")) ? "selected" : "" %>>MPV</option>
            </select>
            <button type="submit">Search</button>
        </form>
    </div>

    <div class="container">
        <h2 style="margin-bottom: 20px;">Available Vehicles</h2>

        <% if (request.getAttribute("error") != null) { %>
            <p style="color:red;"><%= request.getAttribute("error") %></p>
        <% } %>

        <div class="grid">
            <%
                List<String[]> vehicleList = (List<String[]>) request.getAttribute("vehicleList");
                if (vehicleList != null && !vehicleList.isEmpty()) {
                    for (String[] v : vehicleList) {
                        String imageName = v[1];
                        String imgSrc = "images/no-car.jpg";
                        if (imageName != null && !imageName.isEmpty()) {
                            imgSrc = "images/" + imageName.replace(" ", "%20");
                        }
            %>
            <div class="card">
                <img src="<%= imgSrc %>" alt="Car Image" class="card-img">
                <div class="card-body">
                    <div class="card-title"><%= v[3] %></div>
                    <div class="card-plate">Plate: <%= v[2] %></div>
                    <div class="card-details">
                        Seats: <%= v[4] %><br>
                        Mileage: <%= v[5] %> km
                    </div>
                    <div class="card-price">
                        RM <%= v[7] %> <span>/ day</span>
                    </div>
                    <a href="BookVehicleServlet?id=<%= v[0] %>" class="btn-book">Book Now</a>
                </div>
            </div>
            <%
                    }
                } else {
            %>
                <p>No vehicles match your search. Try different criteria.</p>
            <%
                }
            %>
        </div>
    </div>

</body>
</html>
