<%-- 
    Document   : mo_mc
    Created on : Dec 27, 2026, 12:30:24 AM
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

if (s == null || userName == null || !"mo".equalsIgnoreCase(role)) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
}

String notice = (String) request.getAttribute("notice");
String errorMsg = (String) request.getAttribute("errorMessage");
List consultations = (List) request.getAttribute("consultations");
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
        <a href="MoServlet?tab=overview">Overview</a>
        <a href="MoServlet?tab=queue">Appointments Queue</a>
        <a href="MoServlet?tab=diagnoses">Diagnoses &amp; Referrals</a>
        <a class="active" href="MoServlet?tab=mc">Medical Leave</a>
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
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>Issue digital Medical Certificates (MC) for completed consultations.</p></div>
            <span class="user-badge">MO<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Issue Medical Certificate (MC)</h3>
            <form action="MoServlet" method="post">
                <input type="hidden" name="tab" value="mc">
                <input type="hidden" name="action" value="issueMc">
                <div class="form-row">
                    <div class="form-group">
                        <label for="cons-id">Consultation Record</label>
                        <select id="cons-id" name="consultationId" required>
                            <% if (consultations != null && !consultations.isEmpty()) {
                                for (Object obj : consultations) {
                                    Map c = (Map) obj;
                                    Object rawId = c.get("consultationId") != null ? c.get("consultationId") : c.get("apptId");
                                    String consultationId = rawId != null ? rawId.toString().trim() : "";
                                    if (consultationId.isEmpty()) {
                                        continue;
                                    }
                                    String studentId = c.get("studentId") != null ? c.get("studentId").toString() : "";
                                    String diagnosis = c.get("diagnosis") != null ? c.get("diagnosis").toString() : "";
                            %>
                                <option value="<%= esc(consultationId) %>">
                                    #<%= esc(consultationId) %> &mdash; <%= esc(studentId) %><%= !diagnosis.isEmpty() ? " (" + esc(diagnosis) + ")" : "" %>
                                </option>
                            <%  }
                               } else { %>
                                <option value="">No consultations available</option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="mc-days">MC Days</label>
                        <input type="number" id="mc-days" name="mcDays" min="1" max="7" value="1" required>
                    </div>
                </div>
                <button type="submit">Sign &amp; Issue MC</button>
            </form>
        </div>

        <% if (mcRecords != null) { %>
        <div class="card">
            <h3>Issued Medical Certificates</h3>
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
                    <% if (!mcRecords.isEmpty()) {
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
                    <tr><td colspan="6" class="empty-row">No MC records issued yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>
</div>
</body>
</html>