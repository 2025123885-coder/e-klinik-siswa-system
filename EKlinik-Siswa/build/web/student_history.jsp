<%-- 
    Document   : student_history
    Created on : Dec 27, 2026, 12:28:14 AM
    Author     : Admin
--%>

<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient History - E-Klinik Siswa</title>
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

List history = (List) request.getAttribute("historyRecords");
if (history == null) {
    history = (List) request.getAttribute("history");
}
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
        <a class="active" href="StudentServlet?tab=history">Patient History</a>
        <a href="StudentServlet?tab=mc">Medical Leave</a>
        <a href="StudentServlet?tab=archive">Graduation Archive</a>
        <a class="logout-link" href="LogoutServlet">Logout</a>
    </nav>

    <div class="content">
        <div class="welcome-banner">
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>Review your past consultations and prescriptions.</p></div>
            <span class="user-badge">Student<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>My Consultation History</h3>
            <table>
                <thead><tr><th>Date</th><th>Attending Clinician</th><th>Diagnosis</th><th>Notes</th></tr></thead>
                <tbody>
                    <% if (history != null && !history.isEmpty()) {
                        for (Object obj : history) {
                            Map h = (Map) obj;
                            String dateVal = h.get("date") != null ? h.get("date").toString() : "-";
                            String clinician = h.get("officerId") != null
                                    ? h.get("officerId").toString()
                                    : (h.get("clinician") != null ? h.get("clinician").toString() : "MO");
                            String diagnosis = h.get("diagnosis") != null ? h.get("diagnosis").toString() : "-";
                            String notes = h.get("notes") != null ? h.get("notes").toString() : "-";
                    %>
                    <tr>
                        <td><%= esc(dateVal) %></td>
                        <td><%= esc(clinician) %></td>
                        <td><%= esc(diagnosis) %></td>
                        <td><%= esc(notes) %></td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr><td colspan="4" class="empty-row">No consultation history yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>