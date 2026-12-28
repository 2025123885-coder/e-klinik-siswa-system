<%-- 
    Document   : student_mc
    Created on : Dec 27, 2026, 12:28:24 AM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Medical Leave - E-Klinik Siswa</title>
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

int activeMcDays = 0;
Object mcAttr = request.getAttribute("activeMcDays");
if (mcAttr != null) {
    try { activeMcDays = Integer.parseInt(String.valueOf(mcAttr).trim()); } catch (Exception ignored) {}
}
String mcUnit = (activeMcDays == 1) ? "Day" : "Days";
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
        <a href="StudentServlet?tab=overview">Overview</a>
        <a href="StudentServlet?tab=appointments">Appointments</a>
        <a href="StudentServlet?tab=history">Patient History</a>
        <a class="active" href="StudentServlet?tab=mc">Medical Leave</a>
        <a href="StudentServlet?tab=archive">Graduation Archive</a>
        <a class="logout-link" href="LogoutServlet">Logout</a>
    </nav>

    <div class="content">
        <div class="welcome-banner">
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>View and print your issued Medical Certificate (MC).</p></div>
            <span class="user-badge">Student<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card mc-card">
            <h2>UNIVERSITI TEKNOLOGI MARA</h2>
            <p class="subtitle">Digital Medical Certificate (MC)</p>
            <hr class="mc-divider">
            <p>Issued to: <strong><%= esc(userName) %><%= (userId != null && !userId.trim().isEmpty()) ? " (" + esc(userId) + ")" : "" %></strong></p>
            <% if (activeMcDays > 0) { %>
                <p class="metric success"><%= activeMcDays %> <%= mcUnit %> Leave Granted</p>
                <button type="button" class="mc-print-btn" onclick="window.print()">Print / Download MC</button>
            <% } else { %>
                <p class="mc-note">No active MC issued yet. Print option is unavailable until an MO issues an MC.</p>
            <% } %>
        </div>
    </div>
</div>
</body>
</html>