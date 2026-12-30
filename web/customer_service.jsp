<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
<head>
    <title>Customer Service - AR Car Rental</title>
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

        .container { max-width: 900px; margin: 40px auto; padding: 0 20px; }
        h2 { margin-bottom: 20px; color: #000; }
        h3 { margin-bottom: 12px; color: #000; }

        .card {
            background: #fff; border-radius: 10px; padding: 25px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06); margin-bottom: 30px;
            border-top: 5px solid #FFD100;
        }

        /* FAQ */
        .faq-item {
            border-bottom: 1px solid #eee; padding: 12px 0;
        }
        .faq-item:last-child { border-bottom: none; }
        .faq-question { font-weight: bold; cursor: pointer; color: #000; }
        .faq-answer { color: #555; font-size: 14px; margin-top: 6px; display: none; }
        .faq-item.open .faq-answer { display: block; }

        /* Form */
        label { display: block; margin-bottom: 5px; font-weight: bold; font-size: 14px; }
        select, textarea {
            width: 100%; padding: 10px; margin-bottom: 15px;
            border: 1px solid #ccc; border-radius: 6px; font-size: 14px;
        }
        select:focus, textarea:focus {
            outline: none; border-color: #FFD100;
            box-shadow: 0 0 0 2px rgba(255, 209, 0, 0.2);
        }
        .btn {
            padding: 11px 20px; background: #FFD100; color: #000;
            border: none; border-radius: 6px; font-weight: bold;
            font-size: 15px; cursor: pointer;
        }
        .btn:hover { background: #e6bc00; }

        table {
            border-collapse: collapse; width: 100%; background: #fff;
            border-radius: 8px; overflow: hidden;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        th, td { padding: 12px 14px; text-align: left; border-bottom: 1px solid #eee; font-size: 14px; }
        th { background: #000; color: #FFD100; }
        .badge { padding: 4px 10px; border-radius: 12px; font-size: 12px; font-weight: bold; }
        .badge-open { background: #fff3cd; color: #856404; }
        .badge-resolved { background: #d4edda; color: #155724; }
        .error { background: #ffe6e6; color: #d9534f; padding: 10px; border-radius: 6px; margin-bottom: 15px; font-size: 14px; }
    </style>
</head>
<body>

    <div class="navbar">
        <a href="HomeServlet" class="logo">AR Car Rental</a>
        <div class="nav-links">
            <a href="HomeServlet">Home</a>
            <a href="MyBookingsServlet">My Bookings</a>
            <a href="CustomerServiceServlet">Customer Service</a>
            <a href="LogoutServlet">Logout</a>
        </div>
    </div>

    <div class="container">
        <h2>Customer Service</h2>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= request.getAttribute("error") %></div>
        <% } %>

        <!-- FAQ Section -->
        <div class="card">
            <h3>Frequently Asked Questions (FAQ)</h3>
            <div class="faq-item" onclick="this.classList.toggle('open')">
                <div class="faq-question">1. How do I book a car?</div>
                <div class="faq-answer">Browse available vehicles on the home page, click "Book Now", select your dates, pickup location, and add-ons, then pay the 20% deposit to confirm.</div>
            </div>
            <div class="faq-item" onclick="this.classList.toggle('open')">
                <div class="faq-question">2. How is the deposit handled?</div>
                <div class="faq-answer">A 20% deposit of the total rental price is required to confirm your booking. After the vehicle is returned with no damage, the deposit is refunded.</div>
            </div>
            <div class="faq-item" onclick="this.classList.toggle('open')">
                <div class="faq-question">3. What payment methods are accepted?</div>
                <div class="faq-answer">Credit Card, Bank Transfer, and E-Wallet. Upload your receipt after payment for verification.</div>
            </div>
            <div class="faq-item" onclick="this.classList.toggle('open')">
                <div class="faq-question">4. Can I cancel my booking?</div>
                <div class="faq-answer">Yes. Contact our staff or submit a complaint with the "Booking" category and we will assist you.</div>
            </div>
        </div>

        <!-- Complaint Form -->
        <div class="card">
            <h3>Submit a Complaint</h3>
            <form action="SubmitComplaintServlet" method="POST">
                <label>Category</label>
                <select name="category" required>
                    <option value="Booking">Booking</option>
                    <option value="Payment">Payment</option>
                    <option value="Vehicle">Vehicle</option>
                    <option value="Staff">Staff</option>
                    <option value="Other">Other</option>
                </select>

                <label>Description</label>
                <textarea name="description" rows="4" placeholder="Describe your issue..." required></textarea>

                <button type="submit" class="btn">Submit Complaint</button>
            </form>
        </div>

        <!-- Complaint History -->
        <div class="card">
            <h3>My Complaints</h3>
            <table>
                <tr>
                    <th>ID</th><th>Category</th><th>Description</th><th>Submitted</th><th>Status</th>
                </tr>
                <%
                    List<String[]> complaints = (List<String[]>) request.getAttribute("complaints");
                    if (complaints != null && !complaints.isEmpty()) {
                        for (String[] c : complaints) {
                            String status = c[4];
                            String badge = "Open".equalsIgnoreCase(status) ? "badge-open" : "badge-resolved";
                %>
                <tr>
                    <td><%= c[0] %></td>
                    <td><%= c[1] %></td>
                    <td><%= c[2] %></td>
                    <td><%= c[3] %></td>
                    <td><span class="badge <%= badge %>"><%= status %></span></td>
                </tr>
                <%
                        }
                    } else {
                %>
                <tr><td colspan="5">You have not submitted any complaints yet.</td></tr>
                <%
                    }
                %>
            </table>
        </div>
    </div>

</body>
</html>