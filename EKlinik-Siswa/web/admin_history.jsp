<%-- 
    Document   : admin_history
    Created on : Dec 27, 2026, 12:31:09 AM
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
    <title>Patient History &amp; Audit Logs - E-Klinik Siswa</title>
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

// Guard route: only authenticated Clinic Admin can view system audit logs
if (s == null || userName == null || !"admin".equalsIgnoreCase(role)) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
}

String notice = (String) request.getAttribute("notice");
String errorMsg = (String) request.getAttribute("errorMessage");
List auditLogs = (List) request.getAttribute("auditLogs");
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
        <a href="AdminServlet?tab=overview">Overview</a>
        <a href="AdminServlet?tab=appointments">Appointments</a>
        <a class="active" href="AdminServlet?tab=history">Patient History</a>
        <a href="AdminServlet?tab=mc">Medical Leave</a>
        <a href="AdminServlet?tab=archive">Graduation Archive</a>
        <a class="logout-link" href="LogoutServlet">Logout</a>
    </nav>

    <div class="content">
        <% if (notice != null && !notice.trim().isEmpty()) { %>
            <div class="notice-box">
                <span><%= esc(notice) %></span>
            </div>
        <% } %>

        <% if (errorMsg != null && !errorMsg.trim().isEmpty()) { %>
            <div class="notice-box error">
                <span><%= esc(errorMsg) %></span>
            </div>
        <% } %>

        <div class="welcome-banner">
            <div>
                <h2>Welcome, <%= esc(userName) %>!</h2>
                <p>Track clinical updates, inventory restocks, and administrative mutations.</p>
            </div>
            <span class="user-badge">Admin<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Clinic System Audit Logs</h3>
            <table>
                <thead>
                    <tr>
                        <th>Log ID</th>
                        <th>Timestamp</th>
                        <th>Action</th>
                        <th>User</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (auditLogs != null && !auditLogs.isEmpty()) {
                        for (Object obj : auditLogs) {
                            Map log = (Map) obj;
                            String rawId = log.get("logId") != null ? log.get("logId").toString().trim() : "";
                            String logIdDisplay;
                            if (rawId.isEmpty() || "-".equals(rawId)) {
                                logIdDisplay = "-";
                            } else {
                                logIdDisplay = rawId.startsWith("#") ? rawId : "#" + rawId;
                            }
                            String timestamp = log.get("timestamp") != null ? log.get("timestamp").toString() : "-";
                            String action = log.get("action") != null ? log.get("action").toString() : "-";
                            String actor = log.get("user") != null ? log.get("user").toString() : "-";
                    %>
                    <tr>
                        <td><%= esc(logIdDisplay) %></td>
                        <td><%= esc(timestamp) %></td>
                        <td><%= esc(action) %></td>
                        <td><%= esc(actor) %></td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr>
                        <td colspan="4" class="empty-row">No audit logs yet.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>