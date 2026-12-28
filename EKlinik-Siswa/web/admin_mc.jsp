<%-- 
    Document   : admin_mc
    Created on : Dec 27, 2026, 12:31:22 AM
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
    <title>Medical Leave Records - E-Klinik Siswa</title>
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

if (s == null || userName == null || !"admin".equalsIgnoreCase(role)) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
}

String notice = (String) request.getAttribute("notice");
String errorMsg = (String) request.getAttribute("errorMessage");
List mcRecords = (List) request.getAttribute("mcRecords");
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
        <a href="AdminServlet?tab=history">Patient History</a>
        <a class="active" href="AdminServlet?tab=mc">Medical Leave</a>
        <a href="AdminServlet?tab=archive">Graduation Archive</a>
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
            <div>
                <h2>Welcome, <%= esc(userName) %>!</h2>
                <p>Master ledger of Medical Certificates issued across the clinic.</p>
            </div>
            <span class="user-badge">Admin<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Master System Medical Leave Records</h3>
            <table>
                <thead>
                    <tr>
                        <th>MC Ref</th>
                        <th>Student ID</th>
                        <th>Student Name</th>
                        <th>Duration</th>
                        <th>Status</th>
                        <th>Issuer</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (mcRecords != null && !mcRecords.isEmpty()) {
                        for (Object obj : mcRecords) {
                            Map mc = (Map) obj;
                            Object rawRef = mc.get("ref") != null ? mc.get("ref") : mc.get("mcId");
                            String ref = (rawRef != null && !rawRef.toString().trim().isEmpty()) ? rawRef.toString().trim() : "-";
                            String refDisplay = "-".equals(ref) ? "-" : "#" + ref;
                            String studentId = mc.get("studentId") != null ? mc.get("studentId").toString() : "-";
                            String studentName = mc.get("studentName") != null ? mc.get("studentName").toString() : "-";
                            String duration = mc.get("duration") != null ? mc.get("duration").toString() : "1 day(s)";
                            String status = mc.get("status") != null ? mc.get("status").toString() : "Issued";
                            String issuer = mc.get("issuer") != null ? mc.get("issuer").toString() : "MO";
                    %>
                    <tr>
                        <td><%= esc(refDisplay) %></td>
                        <td><%= esc(studentId) %></td>
                        <td><%= esc(studentName) %></td>
                        <td><%= esc(duration) %></td>
                        <td><%= esc(status) %></td>
                        <td><%= esc(issuer) %></td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr><td colspan="6" class="empty-row">No MC records yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>