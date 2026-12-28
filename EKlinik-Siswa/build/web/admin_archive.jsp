<%-- 
    Document   : admin_archive
    Created on : Dec 27, 2026, 12:31:32 AM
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

// Guard route: only authenticated Clinic Admin can access graduation archives
if (s == null || userName == null || !"admin".equalsIgnoreCase(role)) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
}

String notice = (String) request.getAttribute("notice");
String errorMsg = (String) request.getAttribute("errorMessage");
List archiveRecords = (List) request.getAttribute("archiveRecords");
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
        <a href="AdminServlet?tab=mc">Medical Leave</a>
        <a class="active" href="AdminServlet?tab=archive">Graduation Archive</a>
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
                <p>View, archive, or delete graduated student records.</p>
            </div>
            <span class="user-badge">Admin<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="card">
            <h3>Graduation Records</h3>
            <table>
                <thead>
                    <tr>
                        <th>Student ID</th>
                        <th>Name</th>
                        <th>Matric No</th>
                        <th>Grad Year</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (archiveRecords != null && !archiveRecords.isEmpty()) {
                        for (Object obj : archiveRecords) {
                            Map row = (Map) obj;
                            String studentId = row.get("studentId") != null ? row.get("studentId").toString().trim() : "";
                            String name = row.get("name") != null ? row.get("name").toString() : "-";
                            String matricNo = row.get("matricNo") != null ? row.get("matricNo").toString() : "-";
                            String gradYear = row.get("gradYear") != null ? row.get("gradYear").toString() : "-";
                            Object archivedObj = row.get("archived");
                            String archivedVal = archivedObj != null ? archivedObj.toString() : "";
                            boolean isArchived = "1".equals(archivedVal) || "true".equalsIgnoreCase(archivedVal);
                    %>
                    <tr>
                        <td><%= esc(!studentId.isEmpty() ? studentId : "-") %></td>
                        <td><%= esc(name) %></td>
                        <td><%= esc(matricNo) %></td>
                        <td><%= esc(gradYear) %></td>
                        <td>
                            <span class="<%= isArchived ? "pill-ok" : "pill-alert" %>">
                                <%= isArchived ? "Archived" : "Active" %>
                            </span>
                        </td>
                        <td style="white-space: nowrap;">
                            <% if (!studentId.isEmpty()) { %>
                                <div style="display: inline-flex; align-items: center; gap: 8px; flex-wrap: nowrap;">
                                    <% if (!isArchived) { %>
                                        <form action="AdminServlet" method="post" style="display: inline; margin: 0;">
                                            <input type="hidden" name="tab" value="archive">
                                            <input type="hidden" name="action" value="archiveStudent">
                                            <input type="hidden" name="studentId" value="<%= esc(studentId) %>">
                                            <button type="submit" style="white-space: nowrap; width: auto;">Archive</button>
                                        </form>
                                    <% } else { %>
                                        <form action="AdminServlet" method="post" style="display: inline; margin: 0;">
                                            <input type="hidden" name="tab" value="archive">
                                            <input type="hidden" name="action" value="restoreStudent">
                                            <input type="hidden" name="studentId" value="<%= esc(studentId) %>">
                                            <button type="submit" class="secondary" style="white-space: nowrap; width: auto;">Restore</button>
                                        </form>
                                    <% } %>
                                    <form action="AdminServlet" method="post" style="display: inline; margin: 0;"
                                          onsubmit="return confirm('Delete student record <%= esc(studentId) %>?');">
                                        <input type="hidden" name="tab" value="archive">
                                        <input type="hidden" name="action" value="deleteStudent">
                                        <input type="hidden" name="studentId" value="<%= esc(studentId) %>">
                                        <button type="submit" class="danger" style="white-space: nowrap; width: auto;">Delete</button>
                                    </form>
                                </div>
                            <% } else { %>
                                <span>-</span>
                            <% } %>
                        </td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr>
                        <td colspan="6" class="empty-row">No graduation records available.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>