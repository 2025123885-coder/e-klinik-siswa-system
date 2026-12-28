<%--
Document   : admin_appointments
Created on : Dec 27, 2026, 12:30:59 AM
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
    <title>Admin Appointments - E-Klinik Siswa</title>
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
List appointments = (List) request.getAttribute("appointments");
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
        <a class="active" href="AdminServlet?tab=appointments">Appointments</a>
        <a href="AdminServlet?tab=history">Patient History</a>
        <a href="AdminServlet?tab=mc">Medical Leave</a>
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
                <p>Review and override active student appointments across the clinic queue.</p>
            </div>
            <span class="user-badge">Admin<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Admin Appointment Cancellation &amp; Overrides (CRUD: Delete)</h3>
            <table>
                <thead>
                    <tr>
                        <th>Appt ID</th>
                        <th>Student ID</th>
                        <th>Student</th>
                        <th>Reason</th>
                        <th>Date</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (appointments != null && !appointments.isEmpty()) {
                        for (Object obj : appointments) {
                            Map appt = (Map) obj;
                            Object rawId = appt.get("apptId") != null ? appt.get("apptId") : appt.get("id");
                            Object rawDate = appt.get("apptDate") != null ? appt.get("apptDate") : appt.get("date");
                            String apptId = rawId != null ? rawId.toString().trim() : "";
                            String studentId = appt.get("studentId") != null ? appt.get("studentId").toString() : "-";
                            String studentName = appt.get("studentName") != null ? appt.get("studentName").toString() : studentId;
                            String reason = appt.get("reason") != null ? appt.get("reason").toString() : "-";
                            String apptDate = rawDate != null ? rawDate.toString() : "Today";
                            String status = appt.get("status") != null ? appt.get("status").toString() : "Waiting";
                            boolean canCancel = !"Completed".equalsIgnoreCase(status) && !"Cancelled".equalsIgnoreCase(status);
                    %>
                    <tr>
                        <td>#<%= esc(apptId) %></td>
                        <td><%= esc(studentId) %></td>
                        <td><%= esc(studentName) %></td>
                        <td><%= esc(reason) %></td>
                        <td><%= esc(apptDate) %></td>
                        <td><%= esc(status) %></td>
                        <td style="white-space: nowrap;">
                            <% if (!apptId.isEmpty()) { %>
                                <div style="display: inline-flex; gap: 6px; flex-wrap: nowrap;">
                                    <% if (canCancel) { %>
                                        <form action="AdminServlet" method="post" class="inline-form">
                                            <input type="hidden" name="tab" value="appointments">
                                            <input type="hidden" name="action" value="cancelAppointment">
                                            <input type="hidden" name="apptId" value="<%= esc(apptId) %>">
                                            <button type="submit" class="secondary">Cancel</button>
                                        </form>
                                    <% } %>
                                    <form action="AdminServlet" method="post" class="inline-form"
                                          data-confirm="Delete appointment #<%= esc(apptId) %>?"
                                          onsubmit="return confirm(this.getAttribute('data-confirm'));">
                                        <input type="hidden" name="tab" value="appointments">
                                        <input type="hidden" name="action" value="deleteAppointment">
                                        <input type="hidden" name="apptId" value="<%= esc(apptId) %>">
                                        <button type="submit" class="danger">Delete</button>
                                    </form>
                                </div>
                            <% } else { %>
                                <span>-</span>
                            <% } %>
                        </td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr><td colspan="7" class="empty-row">No appointments to manage.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>