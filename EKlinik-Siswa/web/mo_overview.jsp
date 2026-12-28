<%-- 
    Document   : mo_overview
    Created on : Dec 27, 2026, 12:29:53 AM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MO Overview - E-Klinik Siswa</title>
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
String userName = (String) session.getAttribute("userName");
String role = (String) session.getAttribute("role");
String userId = (String) session.getAttribute("userId");

if (userName == null || !"mo".equalsIgnoreCase(role)) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
}

String notice = (String) request.getAttribute("notice");
String errorMsg = (String) request.getAttribute("errorMessage");

Object rawQueue = request.getAttribute("walkInQueue") != null
        ? request.getAttribute("walkInQueue")
        : request.getAttribute("queueCount");
String queueCount = rawQueue != null ? String.valueOf(rawQueue) : "0";
String pendingDiagnoses = request.getAttribute("pendingDiagnoses") != null ? String.valueOf(request.getAttribute("pendingDiagnoses")) : "0";
String totalVisits = request.getAttribute("totalVisits") != null ? String.valueOf(request.getAttribute("totalVisits")) : "0";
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
        <a class="active" href="MoServlet?tab=overview">Overview</a>
        <a href="MoServlet?tab=queue">Appointments Queue</a>
        <a href="MoServlet?tab=diagnoses">Diagnoses &amp; Referrals</a>
        <a href="MoServlet?tab=mc">Medical Leave</a>
        <a href="MoServlet?tab=archive">Archived Profiles</a>
        <a class="logout-link" href="LogoutServlet">Logout</a>
    </nav>

    <div class="content">
        <% if (notice != null && !notice.trim().isEmpty()) { %>
            <div class="notice-box"><span><%= esc(notice) %></span></div>
        <% } %>
        <% if (errorMsg != null && !errorMsg.trim().isEmpty()) { %>
            <div class="notice-box error"><span><%= esc(errorMsg) %></span></div>
        <% } %>

        <div class="welcome-banner">
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>Manage walk-in triage, record diagnoses, and issue Medical Certificates.</p></div>
            <span class="user-badge">MO<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="grid">
            <div class="card"><h3>Walk-in Queue</h3><p class="metric"><%= esc(queueCount) %> Patients</p></div>
            <div class="card"><h3>Pending Diagnoses</h3><p class="metric danger"><%= esc(pendingDiagnoses) %></p></div>
            <div class="card"><h3>Total Clinic Visits</h3><p class="metric"><%= esc(totalVisits) %></p></div>
        </div>
    </div>
</div>
</body>
</html>