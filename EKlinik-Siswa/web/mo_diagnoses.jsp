<%-- 
    Document   : mo_diagnoses
    Created on : Dec 27, 2026, 12:30:12 AM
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
    <title>E-Klinik Siswa - Diagnoses &amp; Referrals</title>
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
List appointments = (List) request.getAttribute("appointments");
List medicines = (List) request.getAttribute("medicines");
List students = (List) request.getAttribute("students");
%>
    <div class="container">
        <header>
            <div class="brand">
                <div class="logo-box"><img src="clinic_siswa.png" alt="E-Klinik Siswa Logo"></div>
                <div class="brand-title"><h1>E-Klinik Siswa</h1><p>Medical Officer Station</p></div>
            </div>
        </header>
        <nav>
            <a href="MoServlet?tab=overview">Overview</a>
            <a href="MoServlet?tab=queue">Appointments Queue</a>
            <a class="active" href="MoServlet?tab=diagnoses">Diagnoses &amp; Referrals</a>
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
                <div><h2>Welcome, <%= esc(userName) %>!</h2><p>Record clinical diagnoses, dispense medication, and log specialist referrals.</p></div>
                <span class="user-badge">MO<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
            </div>

            <div class="card">
                <h3>Record Clinical Diagnosis &amp; Prescription (CRUD: Update)</h3>
                <form action="MoServlet" method="post">
                    <input type="hidden" name="tab" value="diagnoses">
                    <input type="hidden" name="action" value="saveDiagnosis">
                    <div class="form-row">
                        <div class="form-group">
                            <label for="appt-id">Appointment</label>
                            <select id="appt-id" name="appointmentId" required>
                                <% int apptOptions = 0;
                                   if (appointments != null && !appointments.isEmpty()) {
                                    for (Object obj : appointments) {
                                        Map a = (Map) obj;
                                        String status = a.get("status") != null ? a.get("status").toString() : "Pending";
                                        if ("Completed".equalsIgnoreCase(status) || "Cancelled".equalsIgnoreCase(status)) {
                                            continue;
                                        }
                                        Object rawId = a.get("apptId") != null ? a.get("apptId") : a.get("id");
                                        String apptId = rawId != null ? rawId.toString().trim() : "";
                                        if (apptId.isEmpty()) {
                                            continue;
                                        }
                                        String studentId = a.get("studentId") != null ? a.get("studentId").toString() : "";
                                        String reason = a.get("reason") != null ? a.get("reason").toString() : "";
                                        apptOptions++;
                                %>
                                    <option value="<%= esc(apptId) %>">
                                        #<%= esc(apptId) %> &mdash; <%= esc(studentId) %> [<%= esc(status) %>]<%= !reason.isEmpty() ? " (" + esc(reason) + ")" : "" %>
                                    </option>
                                <%  }
                                   }
                                   if (apptOptions == 0) { %>
                                    <option value="">No active appointments available</option>
                                <% } %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="diag-notes">Clinical Diagnosis &amp; Notes</label>
                            <input type="text" id="diag-notes" name="diagnosis" required placeholder="e.g. Viral Fever">
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label for="diag-med">Medicine (MEDICINE)</label>
                            <select id="diag-med" name="medicineId">
                                <option value="">-- No Medication --</option>
                                <% if (medicines != null) {
                                    for (Object obj : medicines) {
                                        Map m = (Map) obj;
                                        String medId = m.get("id") != null ? m.get("id").toString() : "";
                                        String medName = m.get("name") != null ? m.get("name").toString() : "";
                                        String medStock = m.get("stock") != null ? m.get("stock").toString() : "0";
                                %>
                                    <option value="<%= esc(medId) %>">
                                        <%= esc(medName) %> (Stock: <%= esc(medStock) %>)
                                    </option>
                                <%  }
                                   } %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="diag-qty">Prescription Quantity</label>
                            <input type="number" id="diag-qty" name="quantity" min="0" max="50" value="1">
                        </div>
                    </div>
                    <button type="submit">Save Diagnosis Record</button>
                </form>
            </div>

            <div class="card referral-card">
                <h3>Refer Patient to External Specialist (Notes)</h3>
                <form action="MoServlet" method="post">
                    <input type="hidden" name="tab" value="diagnoses">
                    <input type="hidden" name="action" value="saveReferral">
                    <div class="form-group">
                        <label for="ref-sid">Student ID</label>
                        <select id="ref-sid" name="studentId" required>
                            <option value="">-- Select Student --</option>
                            <% if (students != null && !students.isEmpty()) {
                                for (Object obj : students) {
                                    Map s = (Map) obj;
                                    String sid = s.get("studentId") != null ? s.get("studentId").toString().trim() : "";
                                    if (sid.isEmpty()) {
                                        continue;
                                    }
                                    Object archivedObj = s.get("archived");
                                    String archivedVal = archivedObj != null ? archivedObj.toString().trim() : "";
                                    boolean isArchived = "1".equals(archivedVal) || "true".equalsIgnoreCase(archivedVal);
                                    String sname = s.get("name") != null ? s.get("name").toString() : "";
                                    String matric = s.get("matricNo") != null ? s.get("matricNo").toString() : "";
                            %>
                                <option value="<%= esc(sid) %>">
                                    <%= esc(sid) %><%= !sname.isEmpty() ? " - " + esc(sname) : "" %><%= !matric.isEmpty() ? " (" + esc(matric) + ")" : "" %><%= isArchived ? " [Archived]" : "" %>
                                </option>
                            <%  }
                               } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="ref-reason">Preliminary Diagnosis / Reason for Referral</label>
                        <textarea id="ref-reason" name="notes" rows="3" required placeholder="e.g. Chronic migraine requiring specialist review."></textarea>
                    </div>
                    <div class="form-group">
                        <label for="ref-doctor">Specialist Unit</label>
                        <select id="ref-doctor" name="specialistUnit">
                            <option value="Neurology Clinic">Neurology Clinic</option>
                            <option value="Internal Medicine Clinic">Internal Medicine Clinic</option>
                        </select>
                    </div>
                    <button type="submit" class="warning">Save Referral Note</button>
                </form>
            </div>
        </div>
    </div>
</body>
</html>