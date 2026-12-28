<%-- 
    Document   : admin_overview
    Created on : Dec 27, 2026, 12:30:48 AM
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
    <title>Admin Overview - E-Klinik Siswa</title>
    <link rel="stylesheet" href="style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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

    private String escJs(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\")
                .replace("'", "\\'")
                .replace("\"", "\\\"")
                .replace("<", "\\u003c")
                .replace(">", "\\u003e")
                .replace("\r", " ")
                .replace("\n", " ");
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

String totalVisits = request.getAttribute("totalVisits") != null ? String.valueOf(request.getAttribute("totalVisits")) : "0";
String topIllness = request.getAttribute("topIllness") != null ? String.valueOf(request.getAttribute("topIllness")) : "None";
String lowStockCount = request.getAttribute("lowStockCount") != null ? String.valueOf(request.getAttribute("lowStockCount")) : "0";
String archivedCount = request.getAttribute("archivedCount") != null ? String.valueOf(request.getAttribute("archivedCount")) : "0";

List medicines = (List) request.getAttribute("medicines");
List illnessSummary = (List) request.getAttribute("illnessSummary");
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
        <a class="active" href="AdminServlet?tab=overview">Overview</a>
        <a href="AdminServlet?tab=appointments">Appointments</a>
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
                <p>Monitor illness trends, low-stock medicine alerts, and clinic inventory.</p>
            </div>
            <span class="user-badge">Admin<%= (userId != null && !userId.trim().isEmpty()) ? " &bull; " + esc(userId) : "" %></span>
        </div>

        <div class="grid">
            <div class="card"><h3>Total Visits</h3><p class="metric"><%= esc(totalVisits) %></p></div>
            <div class="card"><h3>Top Reported Illness</h3><p class="metric accent"><%= esc(topIllness) %></p></div>
            <div class="card"><h3>Low Stock Alerts</h3><p class="metric danger"><%= esc(lowStockCount) %></p></div>
            <div class="card"><h3>Archived Profiles</h3><p class="metric"><%= esc(archivedCount) %></p></div>
        </div>

        <div class="card">
            <h3>Add Medicine to Inventory (CRUD: Create)</h3>
            <form action="AdminServlet" method="post">
                <input type="hidden" name="tab" value="overview">
                <input type="hidden" name="action" value="addMedicine">
                <div class="form-row">
                    <div class="form-group">
                        <label for="med-name">Medicine Name</label>
                        <input type="text" id="med-name" name="medicineName" required placeholder="e.g. Paracetamol 500mg">
                    </div>
                    <div class="form-group">
                        <label for="med-stock">Initial Stock</label>
                        <input type="number" id="med-stock" name="stockQuantity" min="0" value="50" required>
                    </div>
                    <div class="form-group">
                        <label for="med-reorder">Reorder Level</label>
                        <input type="number" id="med-reorder" name="reorderLevel" min="0" value="15" required>
                    </div>
                </div>
                <button type="submit">Add Medicine</button>
            </form>
        </div>

        <div class="analytics-grid">
            <div class="card">
                <h3>Common Illnesses Distribution</h3>
                <canvas id="illnessChart" height="200"></canvas>
            </div>
            <div class="card">
                <h3>Top Diagnoses Summary</h3>
                <table>
                    <thead>
                        <tr><th>Rank</th><th>Diagnosis</th><th>Cases</th></tr>
                    </thead>
                    <tbody>
                        <% if (illnessSummary != null && !illnessSummary.isEmpty()) {
                            int rank = 1;
                            for (Object obj : illnessSummary) {
                                Map row = (Map) obj;
                                String diag = row.get("diagnosis") != null ? row.get("diagnosis").toString() : "-";
                                String casesVal = row.get("cases") != null ? row.get("cases").toString() : "0";
                        %>
                        <tr>
                            <td>#<%= rank++ %></td>
                            <td><%= esc(diag) %></td>
                            <td><%= esc(casesVal) %></td>
                        </tr>
                        <%  }
                           } else { %>
                        <tr><td colspan="3" class="empty-row">No diagnosis data yet.</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="card">
            <h3>Inventory Alerts (MEDICINE)</h3>
            <table>
                <thead>
                    <tr><th>Medicine</th><th>Stock</th><th>Reorder</th><th>Status</th><th>Action</th></tr>
                </thead>
                <tbody>
                    <% if (medicines != null && !medicines.isEmpty()) {
                        for (Object obj : medicines) {
                            Map m = (Map) obj;
                            String medName = m.get("name") != null ? m.get("name").toString() : "-";
                            String medId = m.get("id") != null ? m.get("id").toString() : "";
                            int stock = 0, reorder = 0;
                            try { stock = Integer.parseInt(m.get("stock") != null ? m.get("stock").toString() : "0"); } catch (Exception ignored) {}
                            try { reorder = Integer.parseInt(m.get("reorderLevel") != null ? m.get("reorderLevel").toString() : "0"); } catch (Exception ignored) {}
                            boolean isLow = stock <= reorder;
                    %>
                    <tr>
                        <td><%= esc(medName) %></td>
                        <td><strong><%= stock %></strong></td>
                        <td><%= reorder %></td>
                        <td><span class="<%= isLow ? "pill-alert" : "pill-ok" %>"><%= isLow ? "Reorder Alert" : "OK" %></span></td>
                        <td>
                            <% if (!medId.trim().isEmpty()) { %>
                                <form action="AdminServlet" method="post" class="inline-form">
                                    <input type="hidden" name="tab" value="overview">
                                    <input type="hidden" name="action" value="restockMedicine">
                                    <input type="hidden" name="medicineId" value="<%= esc(medId) %>">
                                    <button type="submit" class="secondary">+25 Restock</button>
                                </form>
                            <% } else { %>
                                <span>-</span>
                            <% } %>
                        </td>
                    </tr>
                    <%  }
                       } else { %>
                    <tr><td colspan="5" class="empty-row">No medicines in inventory yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script>
    (function () {
        const canvas = document.getElementById('illnessChart');
        if (!canvas || typeof Chart === 'undefined') return;
        const labels = [
            <% if (illnessSummary != null && !illnessSummary.isEmpty()) {
                for (int i = 0; i < illnessSummary.size(); i++) {
                    Map row = (Map) illnessSummary.get(i);
                    String d = row.get("diagnosis") != null ? row.get("diagnosis").toString() : "Other";
                    out.print("'" + escJs(d) + "'" + (i < illnessSummary.size() - 1 ? "," : ""));
                }
            } else { %>
                'Viral Fever', 'Gastritis', 'Migraine', 'Allergic Rhinitis', 'Minor Injury'
            <% } %>
        ];
        const counts = [
            <% if (illnessSummary != null && !illnessSummary.isEmpty()) {
                for (int i = 0; i < illnessSummary.size(); i++) {
                    Map row = (Map) illnessSummary.get(i);
                    String c = row.get("cases") != null ? row.get("cases").toString().trim() : "0";
                    try {
                        Integer.parseInt(c);
                    } catch (NumberFormatException e) {
                        c = "0";
                    }
                    out.print(c + (i < illnessSummary.size() - 1 ? "," : ""));
                }
            } else { %>
                0, 0, 0, 0, 0
            <% } %>
        ];
        new Chart(canvas.getContext('2d'), {
            type: 'bar',
            data: {
                labels: labels,
                datasets: [{
                    label: 'Cases',
                    data: counts,
                    backgroundColor: ['#2563eb', '#3b82f6', '#60a5fa', '#93c5fd', '#bfdbfe'],
                    borderRadius: 6
                }]
            },
            options: {
                responsive: true,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });
    })();
</script>
</body>
</html>
