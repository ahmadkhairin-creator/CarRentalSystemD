<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Book a Vehicle - AR Car Rental</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', Arial, sans-serif; }
        body { background: #f8f8f8; color: #111; }

        .navbar { background: #000; padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; }
        .logo { color: #FFD100; font-size: 24px; font-weight: bold; text-decoration: none; }
        .nav-links a { color: #fff; text-decoration: none; margin-left: 20px; font-weight: 500; }
        .nav-links a:hover { color: #FFD100; }

        /* Two-column layout */
        .page-wrapper {
            max-width: 1050px;
            margin: 40px auto;
            padding: 0 20px;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
            align-items: start;
        }

        /* Left: Vehicle card */
        .vehicle-card {
            background: #fff;
            border-radius: 10px;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            border-top: 5px solid #FFD100;
        }
        .vehicle-card img {
            width: 100%;
            height: 260px;
            object-fit: cover;
            background: #eee;
        }
        .vehicle-details {
            padding: 25px;
        }
        .vehicle-details h2 {
            font-size: 24px;
            margin-bottom: 8px;
            color: #000;
        }
        .vehicle-details .car-type {
            display: inline-block;
            background: #FFD100;
            color: #000;
            font-size: 12px;
            font-weight: bold;
            padding: 3px 10px;
            border-radius: 12px;
            margin-bottom: 12px;
        }
        .vehicle-details p {
            font-size: 14px;
            color: #444;
            line-height: 1.9;
        }
        .vehicle-details .price {
            font-size: 22px;
            font-weight: bold;
            color: #000;
            margin-top: 15px;
            padding-top: 15px;
            border-top: 1px solid #eee;
        }
        .vehicle-details .price span {
            font-size: 14px;
            font-weight: normal;
            color: #666;
        }

        /* Right: Booking form */
        .booking-form {
            background: #fff;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            border-top: 5px solid #FFD100;
        }
        .booking-form h2 {
            text-align: center;
            margin-bottom: 20px;
            color: #000;
        }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 6px; font-weight: 600; color: #333; font-size: 14px; }
        input, select {
            width: 100%; padding: 11px; border: 1px solid #ddd;
            border-radius: 6px; font-size: 14px;
        }
        input:focus, select:focus {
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
        .hint { background: #fffbe6; color: #856404; padding: 10px; border-radius: 6px; font-size: 13px; margin-bottom: 15px; }

        .flatpickr-day.disabled {
            background: #eee !important;
            color: #aaa !important;
            cursor: not-allowed;
            text-decoration: line-through;
        }

        /* Responsive for mobile */
        @media (max-width: 768px) {
            .page-wrapper {
                grid-template-columns: 1fr;
            }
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

    <div class="page-wrapper">

        <!-- LEFT: Vehicle Details -->
        <div class="vehicle-card">
            <%
                String[] vehicle = (String[]) request.getAttribute("vehicle");
                if (vehicle != null && vehicle[1] != null) {
                    String imgName = vehicle[8];
                    String imgSrc = (imgName != null && !imgName.isEmpty())
                                    ? "images/" + imgName.replace(" ", "%20")
                                    : "images/no-car.jpg";
            %>
            <img src="<%= imgSrc %>" alt="Vehicle Image">
            <div class="vehicle-details">
                <h2><%= vehicle[0] %> <%= vehicle[1] %></h2>
                <span class="car-type"><%= vehicle[2] %></span>
                <p>
                    <strong>Plate No:</strong> <%= vehicle[3] %><br>
                    <strong>Seats:</strong> <%= vehicle[4] %><br>
                    <strong>Mileage:</strong> <%= vehicle[5] %> km<br>
                    <strong>Status:</strong> <%= vehicle[7] %>
                </p>
                <div class="price">
                    RM <%= vehicle[6] %> <span>/ day</span>
                </div>
            </div>
            <%
                }
            %>
        </div>

        <!-- RIGHT: Booking Form -->
        <div class="booking-form">
            <h2>Book This Vehicle</h2>

            <% if (request.getAttribute("error") != null) { %>
                <div class="error"><%= request.getAttribute("error") %></div>
            <% } %>

            <%
                List<String> blockedDates = (List<String>) request.getAttribute("blockedDates");
                if (blockedDates != null && !blockedDates.isEmpty()) {
            %>
                <div class="hint">Some dates are greyed out because the vehicle is already booked on those days.</div>
            <%
                }
            %>

            <form action="CreateBookingServlet" method="POST">
                <input type="hidden" name="vehicleId" value="<%= request.getAttribute("vehicleId") %>">

                <div class="form-group">
                    <label>Start Date</label>
                    <input type="text" id="startDate" name="startDate" placeholder="Select start date" required>
                </div>
                <div class="form-group">
                    <label>End Date</label>
                    <input type="text" id="endDate" name="endDate" placeholder="Select end date" required>
                </div>
                <div class="form-group">
                    <label>Pickup Location</label>
                    <input type="text" name="pickupLocation" placeholder="e.g. Kuala Lumpur Branch" required>
                </div>
                <div class="form-group">
                    <label>Add-Ons</label>
                    <select name="addOns">
                        <option value="None">None</option>
                        <option value="GPS">GPS (RM 20/day)</option>
                        <option value="Child Seat">Child Seat (RM 15/day)</option>
                        <option value="Full Insurance">Full Insurance (RM 50/day)</option>
                    </select>
                </div>
                <button type="submit" class="btn-submit">Confirm Booking</button>
            </form>
        </div>

    </div>

    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
    <script>
        var disabledDates = [
            <% if (blockedDates != null) {
                 for (int i = 0; i < blockedDates.size(); i++) { %>
                    "<%= blockedDates.get(i) %>"<%= (i < blockedDates.size() - 1 ? "," : "") %>
            <%   }
               } %>
        ];

        const startPicker = flatpickr("#startDate", {
            dateFormat: "Y-m-d",
            minDate: "today",
            disable: disabledDates
        });

        const endPicker = flatpickr("#endDate", {
            dateFormat: "Y-m-d",
            minDate: "today",
            disable: disabledDates
        });

        document.getElementById("startDate").addEventListener("change", function() {
            if (this.value) {
                endPicker.set("minDate", this.value);
            }
        });
    </script>

</body>
</html>