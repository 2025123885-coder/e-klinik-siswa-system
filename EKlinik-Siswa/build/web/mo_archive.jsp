<%-- 
    Document   : mo_archive
    Created on : Dec 27, 2026, 12:30:36 AM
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
    <title>Archived Profiles - E-Klinik Siswa</title>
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
List archivedStudents = (List) request.getAttribute("archiveRecords");
if (archivedStudents == null) {
    archivedStudents = (List) request.getAttribute("archivedStudents");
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
        <a href="MoServlet?tab=overview">Overview</a>
        <a href="MoServlet?tab=queue">Appointments Queue</a>
        <a href="MoServlet?tab=diagnoses">Diagnoses &amp; Referrals</a>
        <a href="MoServlet?tab=mc">Medical Leave</a>
        <a class="active" href="MoServlet?tab=archive">Archived Profiles</a>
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
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>Read-only archived patient profiles for graduated students.</p></div>
            <span class="user-badge">MO<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Read-Only Archived Patient Profiles</h3>
            <table>
                <thead>
                    <tr><th>Student ID</th><th>Name</th><th>Matric No</th><th>Grad Year</th><th>Status</th></tr>
                </thead>
                <tbody>
                    <% if (archivedStudents != null && !archivedStudents.isEmpty()) {
                        for (Object obj : archivedStudents) {
                            Map s = (Map) obj;
                            String studentId = s.get("studentId") != null ? s.get("studentId").toString() : "-";
                            String name = s.get("name") != null ? s.get("name").toString() : "-";
                            String matricNo = s.get("matricNo") != null ? s.get("matricNo").toString() : "-";
                            String gradYear = s.get("gradYear") != null ? s.get("gradYear").toString() : "-";
                    %>
                    <tr>
                        <td><%= esc(studentId) %></td>
                        <td><%= esc(name) %></td>
                        <td><%= esc(matricNo) %></td>
                        <td><%= esc(gradYear) %></td>
                        <td><span class="pill-ok">Archived</span></td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr><td colspan="5" class="empty-row">No archived patient profiles yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>