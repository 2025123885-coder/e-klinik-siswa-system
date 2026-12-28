<%-- 
    Document   : mo_queue
    Created on : Dec 27, 2026, 12:30:03 AM
    Author     : Admin
--%>

<%@page import="java.time.LocalDate"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Appointments Queue - E-Klinik Siswa</title>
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

    private LocalDate parseDatePrefix(Object rawDate) {
        if (rawDate == null) {
            return null;
        }
        String s = rawDate.toString().trim();
        if (s.length() < 10) {
            return null;
        }
        try {
            return LocalDate.parse(s.substring(0, 10));
        } catch (Exception ignored) {
            return null;
        }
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
List queue = (List) request.getAttribute("queueList");
if (queue == null) {
    queue = (List) request.getAttribute("appointments");
}
if (queue == null) {
    queue = (List) request.getAttribute("queue");
}

LocalDate today = LocalDate.now();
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
        <a class="active" href="MoServlet?tab=queue">Appointments Queue</a>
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
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>Call waiting students into consultation rooms.</p></div>
            <span class="user-badge">MO<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Patient Check-In &amp; Consultation Triage (CRUD: Read/Update)</h3>
            <table>
                <thead>
                    <tr><th>Token</th><th>Student ID</th><th>Name</th><th>Symptom</th><th>Status</th><th>Action</th></tr>
                </thead>
                <tbody>
                    <% if (queue != null && !queue.isEmpty()) {
                        for (Object obj : queue) {
                            Map item = (Map) obj;
                            String apptId = item.get("apptId") != null ? item.get("apptId").toString() : "";
                            String studentId = item.get("studentId") != null ? item.get("studentId").toString() : "-";
                            String studentName = item.get("studentName") != null ? item.get("studentName").toString() : "-";
                            String reason = item.get("reason") != null ? item.get("reason").toString() : "-";
                            String status = item.get("status") != null ? item.get("status").toString() : "Pending";

                            Object rawDate = item.get("apptDate");
                            if (rawDate == null) {
                                rawDate = item.get("date");
                            }
                            LocalDate apptDate = parseDatePrefix(rawDate);
                            String timingBadge = null;
                            if (apptDate != null) {
                                if (apptDate.isAfter(today)) {
                                    timingBadge = "Advance Booking (" + apptDate + ")";
                                } else if (apptDate.isBefore(today)) {
                                    timingBadge = "Past Date (" + apptDate + ")";
                                }
                            }

                            boolean canCall = !"Completed".equalsIgnoreCase(status) && !"Cancelled".equalsIgnoreCase(status);
                    %>
                    <tr>
                        <td>#<%= esc(apptId) %></td>
                        <td><%= esc(studentId) %></td>
                        <td><%= esc(studentName) %></td>
                        <td><%= esc(reason) %></td>
                        <td>
                            <%= esc(status) %>
                            <% if (timingBadge != null) { %>
                                <br><small><%= esc(timingBadge) %></small>
                            <% } %>
                        </td>
                        <td>
                            <% if (canCall && !apptId.isEmpty()) { %>
                                <form action="MoServlet" method="post" class="inline-form">
                                    <input type="hidden" name="tab" value="queue">
                                    <input type="hidden" name="action" value="callPatient">
                                    <input type="hidden" name="apptId" value="<%= esc(apptId) %>">
                                    <button type="submit"><%= "In Consultation".equalsIgnoreCase(status) ? "In Room 1" : "Call In" %></button>
                                </form>
                            <% } else { %>
                                <span>-</span>
                            <% } %>
                        </td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr><td colspan="6" class="empty-row">No patients in queue.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>