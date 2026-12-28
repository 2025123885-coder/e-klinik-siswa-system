<%-- 
    Document   : student_appointments
    Created on : Dec 27, 2026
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
    <title>Appointments - E-Klinik Siswa</title>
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

String notice = (String) request.getAttribute("notice");
String errorMsg = (String) request.getAttribute("errorMessage");

Integer patientsAheadObj = (Integer) request.getAttribute("patientsAhead");
Integer estWaitObj = (Integer) request.getAttribute("estimatedWaitMins");
int patientsAhead = patientsAheadObj != null ? patientsAheadObj : 0;
int estWaitMins = estWaitObj != null ? estWaitObj : 0;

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
                <p>Student Health &amp; Appointments Portal</p>
            </div>
        </div>
    </header>

    <nav>
        <a href="StudentServlet?tab=overview">Overview</a>
        <a class="active" href="StudentServlet?tab=appointments">Appointments</a>
        <a href="StudentServlet?tab=history">Patient History</a>
        <a href="StudentServlet?tab=mc">Medical Leave</a>
        <a href="StudentServlet?tab=archive">Graduation Archive</a>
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
            <div><h2>Welcome, <%= esc(userName) %>!</h2><p>E-Klinik Siswa workspace ready.</p></div>
            <span class="user-badge">Student<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Queue Estimation Calculator (Business Logic)</h3>
            <p class="muted">Algorithm: Pending Queue &times; 15 Mins Avg. Consultation Time</p>
            <p>Patients Ahead: <strong><%= patientsAhead %></strong> | Est. Waiting Time: <strong><%= estWaitMins %> mins</strong></p>
        </div>

        <div class="card">
            <h3>Book Appointment (CRUD: Create)</h3>
            <form action="StudentServlet" method="post">
                <input type="hidden" name="tab" value="appointments">
                <input type="hidden" name="action" value="bookAppointment">
                <div class="form-group">
                    <label for="reason">Reason for Visit</label>
                    <input type="text" id="reason" name="reason" placeholder="e.g. Fever &amp; Cough" required>
                </div>
                <div class="form-group">
                    <label for="apptDate">Date &amp; Time</label>
                    <input type="datetime-local" id="apptDate" name="apptDate" required>
                </div>
                <button type="submit">Submit Appointment</button>
            </form>
        </div>

        <div class="card">
            <h3>My Appointments</h3>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Reason for Visit</th>
                        <th>Date &amp; Time</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (appointments != null && !appointments.isEmpty()) {
                        for (Object obj : appointments) {
                            Map appt = (Map) obj;
                            Object rawId = appt.get("apptId");
                            String id = rawId != null ? rawId.toString().trim() : "";
                            String displayId = !id.isEmpty() ? id : "-";
                            String reason = appt.get("reason") != null ? appt.get("reason").toString() : "-";
                            String date = appt.get("apptDate") != null ? appt.get("apptDate").toString() : "-";
                            String status = appt.get("status") != null ? appt.get("status").toString() : "Pending";
                            boolean canCancel = "Pending".equalsIgnoreCase(status) && !id.isEmpty();
                    %>
                    <tr>
                        <td>#<%= esc(displayId) %></td>
                        <td><%= esc(reason) %></td>
                        <td><%= esc(date) %></td>
                        <td><%= esc(status) %></td>
                        <td>
                            <% if (canCancel) { %>
                                <form action="StudentServlet" method="post" class="inline-form"
                                      onsubmit="return confirm('Cancel appointment #<%= esc(id) %>?');">
                                    <input type="hidden" name="tab" value="appointments">
                                    <input type="hidden" name="action" value="cancelAppointment">
                                    <input type="hidden" name="apptId" value="<%= esc(id) %>">
                                    <button type="submit">Cancel</button>
                                </form>
                            <% } else { %>
                                <span>-</span>
                            <% } %>
                        </td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr><td colspan="5" class="empty-row">No appointments found.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>