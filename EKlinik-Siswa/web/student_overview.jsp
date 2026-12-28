<%-- 
    Document   : student_overview.jsp
    Created on : Dec 27, 2026, 12:27:49 AM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Overview - E-Klinik Siswa</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<%!
    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>
<%
HttpSession s = request.getSession(false);
String userName = s != null ? (String) s.getAttribute("userName") : null;
String role = s != null ? (String) s.getAttribute("role") : null;
String userId = s != null ? (String) s.getAttribute("userId") : null;

if (s == null || userName == null || !"student".equalsIgnoreCase(role)) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
}

String upcomingAppts = request.getAttribute("upcomingAppointments") != null ? String.valueOf(request.getAttribute("upcomingAppointments")) : "0";
String activeMcDays = request.getAttribute("activeMcDays") != null ? String.valueOf(request.getAttribute("activeMcDays")) : "0";
String totalVisits = request.getAttribute("totalVisits") != null ? String.valueOf(request.getAttribute("totalVisits")) : "0";

int mcCount = 0;
try {
    mcCount = Integer.parseInt(activeMcDays.trim());
} catch (NumberFormatException ignored) {
}
String mcUnit = (mcCount == 1) ? "Day" : "Days";
%>

<div class="container">
    <header>
        <div class="brand">
            <div class="logo-box">
                <img src="clinic_siswa.png" alt="E-Klinik Siswa Logo">
            </div>
            <div class="brand-title">
                <h1>E-Klinik Siswa</h1>
                <p>Campus Health &amp; Medical Leave Portal</p>
            </div>
        </div>
    </header>

    <nav>
        <a class="active" href="StudentServlet?tab=overview">Overview</a>
        <a href="StudentServlet?tab=appointments">Appointments</a>
        <a href="StudentServlet?tab=history">Patient History</a>
        <a href="StudentServlet?tab=mc">Medical Leave</a>
        <a href="StudentServlet?tab=archive">Graduation Archive</a>
        <a class="logout-link" href="LogoutServlet">Logout</a>
    </nav>

    <div class="content">
        <div class="welcome-banner">
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>Check your live queue estimation, consultation history, and MC status.</p></div>
            <span class="user-badge">Student<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="grid">
            <div class="card"><h3>Upcoming Appointments</h3><p class="metric"><%= esc(upcomingAppts) %></p></div>
            <div class="card"><h3>Active MC Leave</h3><p class="metric success"><%= esc(activeMcDays) %> <%= mcUnit %></p></div>
            <div class="card"><h3>Total Visits</h3><p class="metric"><%= esc(totalVisits) %></p></div>
        </div>
    </div>
</div>
</body>
</html>