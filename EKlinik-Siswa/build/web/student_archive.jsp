<%-- 
    Document   : student_archive
    Created on : Dec 27, 2026, 12:29:00 AM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Graduation Archive - E-Klinik Siswa</title>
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

Object archivedAttr = request.getAttribute("archived");
String archivedVal = archivedAttr != null ? String.valueOf(archivedAttr).trim() : "0";
boolean isArchived = "1".equals(archivedVal) || "true".equalsIgnoreCase(archivedVal);
String archiveStatus = request.getAttribute("archiveStatus") != null
        ? String.valueOf(request.getAttribute("archiveStatus"))
        : (isArchived ? "Archived" : "Active Student");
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
        <a href="StudentServlet?tab=mc">Medical Leave</a>
        <a class="active" href="StudentServlet?tab=archive">Graduation Archive</a>
        <a class="logout-link" href="LogoutServlet">Logout</a>
    </nav>

    <div class="content">
        <div class="welcome-banner">
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>Check your graduation record archiving status.</p></div>
            <span class="user-badge">Student<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Graduation Record Status</h3>
            <p>Status: <strong><%= esc(archiveStatus) %></strong></p>
        </div>
    </div>
</div>
</body>
</html>