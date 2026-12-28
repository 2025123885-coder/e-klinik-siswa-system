/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Year;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 *
 * @author Admin
 */
public class AdminServlet extends HttpServlet {

    private static final String DB_URL = "jdbc:derby://localhost:1527/eklinik";
    private static final String DB_USER = "app";
    private static final String DB_PASS = "app";

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

HttpSession session = request.getSession(false);
        String role = session != null ? (String) session.getAttribute("role") : null;
        String userId = session != null ? (String) session.getAttribute("userId") : "ADM-01";
        if (session == null || !"admin".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String tab = request.getParameter("tab");
        if (tab == null || tab.trim().isEmpty()) {
            tab = "overview";
        }

        String action = request.getParameter("action");

        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                if ("POST".equalsIgnoreCase(request.getMethod()) && action != null) {
                    handlePostAction(conn, request, action, userId);
                }
                loadTabData(conn, request, tab);
            }
        } catch (ClassNotFoundException e) {
            request.setAttribute("errorMessage", "Derby JDBC driver not found.");
        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Database error: " + e.getMessage());
        }

        if ("appointments".equals(tab)) {
            request.getRequestDispatcher("admin_appointments.jsp").forward(request, response);
        } else if ("history".equals(tab)) {
            request.getRequestDispatcher("admin_history.jsp").forward(request, response);
        } else if ("mc".equals(tab)) {
            request.getRequestDispatcher("admin_mc.jsp").forward(request, response);
        } else if ("archive".equals(tab)) {
            request.getRequestDispatcher("admin_archive.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("admin_overview.jsp").forward(request, response);
        }
    }

    private void handlePostAction(Connection conn, HttpServletRequest request, String action, String userId) throws SQLException {
        String adminId = (userId != null && !userId.trim().isEmpty()) ? userId : "ADM-01";

        if ("addMedicine".equals(action)) {
            String medName = trimOrNull(request.getParameter("medicineName"));
            String stockStr = request.getParameter("stockQuantity");
            String reorderStr = request.getParameter("reorderLevel");

            if (medName == null) {
                request.setAttribute("errorMessage", "Medicine name is required.");
                return;
            }

            int stock;
            int reorder;
            try {
                stock = Integer.parseInt(stockStr);
                reorder = Integer.parseInt(reorderStr);
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "Stock and reorder level must be valid numbers.");
                return;
            }

            String sql = "INSERT INTO APP.MEDICINE (MEDICINE_NAME, MEDICINE_STOCK_QUANTITY, MEDICINE_REORDER_LEVEL) VALUES (?, ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, medName);
                ps.setInt(2, Math.max(0, stock));
                ps.setInt(3, Math.max(0, reorder));
                ps.executeUpdate();
            }
            insertAuditLogSafe(conn, "admin", adminId, "Added medicine: " + medName);
            request.setAttribute("notice", "Added medicine: " + medName + ".");
        } else if ("restockMedicine".equals(action)) {
            String medIdStr = trimOrNull(request.getParameter("medicineId"));
            if (medIdStr == null) {
                request.setAttribute("errorMessage", "Invalid medicine ID.");
                return;
            }
            String sql = "UPDATE APP.MEDICINE SET MEDICINE_STOCK_QUANTITY = MEDICINE_STOCK_QUANTITY + 25 WHERE MEDICINE_ID = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                try {
                    ps.setInt(1, Integer.parseInt(medIdStr));
                } catch (NumberFormatException e) {
                    ps.setString(1, medIdStr);
                }
                int updated = ps.executeUpdate();
                if (updated > 0) {
                    insertAuditLogSafe(conn, "admin", adminId, "Restocked +25 units for medicine #" + medIdStr);
                    request.setAttribute("notice", "Restocked +25 units for medicine #" + medIdStr + ".");
                } else {
                    request.setAttribute("errorMessage", "Medicine not found for restock.");
                }
            }
        } else if ("cancelAppointment".equals(action)) {
            String apptIdStr = trimOrNull(request.getParameter("apptId"));
            if (apptIdStr == null) {
                request.setAttribute("errorMessage", "Invalid appointment ID.");
                return;
            }
            String sql = "UPDATE APP.APPOINTMENT SET APPT_STATUS = 'Cancelled', ADMIN_ID = ? WHERE APPT_ID = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, adminId);
                try {
                    ps.setInt(2, Integer.parseInt(apptIdStr));
                } catch (NumberFormatException e) {
                    ps.setString(2, apptIdStr);
                }
                int updated = ps.executeUpdate();
                if (updated > 0) {
                    insertAuditLogSafe(conn, "admin", adminId, "Cancelled appointment #" + apptIdStr);
                    request.setAttribute("notice", "Cancelled appointment #" + apptIdStr + ".");
                } else {
                    request.setAttribute("errorMessage", "Appointment not found.");
                }
            }
        } else if ("deleteAppointment".equals(action)) {
            String apptIdStr = trimOrNull(request.getParameter("apptId"));
            if (apptIdStr == null) {
                request.setAttribute("errorMessage", "Invalid appointment ID.");
                return;
            }
            String sql = "DELETE FROM APP.APPOINTMENT WHERE APPT_ID = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                try {
                    ps.setInt(1, Integer.parseInt(apptIdStr));
                } catch (NumberFormatException e) {
                    ps.setString(1, apptIdStr);
                }
                int deleted = ps.executeUpdate();
                if (deleted > 0) {
                    insertAuditLogSafe(conn, "admin", adminId, "Deleted appointment #" + apptIdStr);
                    request.setAttribute("notice", "Deleted appointment #" + apptIdStr + ".");
                } else {
                    request.setAttribute("errorMessage", "Appointment not found.");
                }
            }
        } else if ("addArchiveCandidate".equals(action)) {
            String studentId = trimOrNull(request.getParameter("studentId"));
            String studentName = trimOrNull(request.getParameter("studentName"));
            String gradYearStr = trimOrNull(request.getParameter("gradYear"));
            if (studentId == null || studentName == null) {
                request.setAttribute("errorMessage", "Student ID and name are required.");
                return;
            }
            int gradYear = Year.now().getValue();
            if (gradYearStr != null) {
                try {
                    gradYear = Integer.parseInt(gradYearStr);
                } catch (NumberFormatException e) {
                    request.setAttribute("errorMessage", "Graduation year must be a valid number.");
                    return;
                }
            }

            String sql = "INSERT INTO APP.STUDENT (STUDENT_ID, STUDENT_MATRIC_NO, STUDENT_NAME, STUDENT_EMAIL, STUDENT_PASSWORD, STUDENT_GRADUATION_YEAR, STUDENT_IS_ARCHIVED) "
                    + "VALUES (?, ?, ?, ?, 'changeme123', ?, 0)";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, studentId);
                ps.setString(2, studentId);
                ps.setString(3, studentName);
                ps.setString(4, studentId.toLowerCase() + "@student.local");
                ps.setInt(5, gradYear);
                ps.executeUpdate();
            }
            insertAuditLogSafe(conn, "admin", adminId, "Added graduation candidate: " + studentId);
            request.setAttribute("notice", "Added graduation candidate: " + studentId + ".");
        } else if ("archiveStudent".equals(action)) {
            updateArchiveFlag(conn, request, adminId, 1, "Archived student record.");
        } else if ("restoreStudent".equals(action)) {
            updateArchiveFlag(conn, request, adminId, 0, "Restored student record.");
        } else if ("deleteStudent".equals(action)) {
            String studentId = trimOrNull(request.getParameter("studentId"));
            if (studentId == null) {
                return;
            }
            try (PreparedStatement ps = conn.prepareStatement("DELETE FROM APP.STUDENT WHERE STUDENT_ID = ?")) {
                ps.setString(1, studentId);
                ps.executeUpdate();
            }
            insertAuditLogSafe(conn, "admin", adminId, "Deleted student record: " + studentId);
            request.setAttribute("notice", "Deleted student record: " + studentId + ".");
        }
    }

    private void updateArchiveFlag(Connection conn, HttpServletRequest request, String adminId, int flag, String msg) throws SQLException {
        String studentId = trimOrNull(request.getParameter("studentId"));
        if (studentId == null) {
            return;
        }
        try (PreparedStatement ps = conn.prepareStatement("UPDATE APP.STUDENT SET STUDENT_IS_ARCHIVED = ? WHERE STUDENT_ID = ?")) {
            ps.setInt(1, flag);
            ps.setString(2, studentId);
            ps.executeUpdate();
        }
        if (flag == 1) {
            try (PreparedStatement psAppt = conn.prepareStatement(
                    "UPDATE APP.APPOINTMENT SET APPT_STATUS = 'Cancelled', ADMIN_ID = ? WHERE STUDENT_ID = ? AND APPT_STATUS = 'Pending'")) {
                psAppt.setString(1, adminId);
                psAppt.setString(2, studentId);
                psAppt.executeUpdate();
            }
        }
        insertAuditLogSafe(conn, "admin", adminId, (flag == 1 ? "Archived" : "Restored") + " student " + studentId);
        request.setAttribute("notice", msg + " (" + studentId + ")");
    }

    private void loadTabData(Connection conn, HttpServletRequest request, String tab) throws SQLException {
        List medicines = new ArrayList();
        int lowStock = 0;
        String medSql = "SELECT MEDICINE_ID, MEDICINE_NAME, MEDICINE_STOCK_QUANTITY, MEDICINE_REORDER_LEVEL FROM APP.MEDICINE ORDER BY MEDICINE_NAME";
        try (PreparedStatement ps = conn.prepareStatement(medSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int stock = rs.getInt("MEDICINE_STOCK_QUANTITY");
                int reorder = rs.getInt("MEDICINE_REORDER_LEVEL");
                if (stock <= reorder) {
                    lowStock++;
                }
                Map row = new HashMap();
                row.put("id", String.valueOf(rs.getObject("MEDICINE_ID")));
                row.put("name", rs.getString("MEDICINE_NAME"));
                row.put("stock", String.valueOf(stock));
                row.put("reorderLevel", String.valueOf(reorder));
                medicines.add(row);
            }
        }
        request.setAttribute("medicines", medicines);
        request.setAttribute("lowStockCount", lowStock);

        int archivedCount = 0;
        List archiveRecords = new ArrayList();
        String stuSql = "SELECT STUDENT_ID, STUDENT_NAME, STUDENT_MATRIC_NO, STUDENT_GRADUATION_YEAR, STUDENT_IS_ARCHIVED FROM APP.STUDENT ORDER BY STUDENT_ID";
        try (PreparedStatement ps = conn.prepareStatement(stuSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int isArch = rs.getInt("STUDENT_IS_ARCHIVED");
                if (isArch == 1) {
                    archivedCount++;
                }
                if ("archive".equals(tab)) {
                    Map row = new HashMap();
                    row.put("studentId", rs.getString("STUDENT_ID"));
                    row.put("name", rs.getString("STUDENT_NAME"));
                    row.put("matricNo", rs.getString("STUDENT_MATRIC_NO"));
                    Object gy = rs.getObject("STUDENT_GRADUATION_YEAR");
                    row.put("gradYear", gy != null ? gy.toString() : "-");
                    row.put("archived", String.valueOf(isArch));
                    archiveRecords.add(row);
                }
            }
        }
        request.setAttribute("archivedCount", archivedCount);
        request.setAttribute("archiveRecords", archiveRecords);

        request.setAttribute("appointments", loadAppointmentsSafe(conn));
        request.setAttribute("totalVisits", countRowsSafe(conn, "SELECT COUNT(*) FROM APP.CONSULTATION"));

        List illnessSummary = new ArrayList();
        String diagSql = "SELECT DIAGNOSIS_NOTES, COUNT(*) AS CNT FROM APP.CONSULTATION "
                + "WHERE DIAGNOSIS_NOTES IS NOT NULL AND TRIM(DIAGNOSIS_NOTES) <> '' "
                + "GROUP BY DIAGNOSIS_NOTES ORDER BY CNT DESC";
        try (PreparedStatement ps = conn.prepareStatement(diagSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map row = new HashMap();
                row.put("diagnosis", rs.getString("DIAGNOSIS_NOTES"));
                row.put("cases", String.valueOf(rs.getInt("CNT")));
                illnessSummary.add(row);
            }
        } catch (SQLException ignored) {
        }
        request.setAttribute("illnessSummary", illnessSummary);
        if (!illnessSummary.isEmpty()) {
            Map top = (Map) illnessSummary.get(0);
            request.setAttribute("topIllness", top.get("diagnosis"));
        } else {
            request.setAttribute("topIllness", "None");
        }

        if ("history".equals(tab)) {
            request.setAttribute("auditLogs", loadAuditLogsSafe(conn));
        }
        if ("mc".equals(tab)) {
            request.setAttribute("mcRecords", loadMcRecordsSafe(conn));
        }
    }

    private List loadAppointmentsSafe(Connection conn) {
        List list = new ArrayList();
        String sqlJoin = "SELECT a.APPT_ID, a.STUDENT_ID, s.STUDENT_NAME, s.STUDENT_IS_ARCHIVED, "
                + "a.APPT_REASON, a.APPT_DATE, a.APPT_STATUS "
                + "FROM APP.APPOINTMENT a LEFT JOIN APP.STUDENT s ON a.STUDENT_ID = s.STUDENT_ID "
                + "ORDER BY a.APPT_ID DESC";
        try (PreparedStatement ps = conn.prepareStatement(sqlJoin);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map row = new HashMap();
                String apptId = String.valueOf(rs.getObject("APPT_ID"));
                String studentId = rs.getString("STUDENT_ID");
                String studentName = rs.getString("STUDENT_NAME");
                int isArchived = rs.getInt("STUDENT_IS_ARCHIVED");
                row.put("apptId", apptId);
                row.put("id", apptId);
                row.put("studentId", studentId != null ? studentId : "-");
                row.put("studentName", (studentName != null && !studentName.trim().isEmpty()) ? studentName : "-");
                row.put("archived", String.valueOf(isArchived));
                row.put("reason", rs.getString("APPT_REASON"));
                row.put("apptDate", String.valueOf(rs.getObject("APPT_DATE")));
                row.put("date", String.valueOf(rs.getObject("APPT_DATE")));
                String status = rs.getString("APPT_STATUS");
                row.put("status", status != null ? status : "Pending");
                list.add(row);
            }
        } catch (SQLException ignored) {
        }
        return list;
    }

    private List loadMcRecordsSafe(Connection conn) {
        List list = new ArrayList();
        String sql = "SELECT mc.MED_CERT_ID, a.STUDENT_ID, s.STUDENT_NAME, c.MED_OFFICER_ID, "
                + "mc.MED_CERT_DAYS, mc.MED_CERT_STATUS "
                + "FROM APP.MEDICAL_CERTIFICATE mc "
                + "LEFT JOIN APP.CONSULTATION c ON mc.CONSULTATION_ID = c.CONSULTATION_ID "
                + "LEFT JOIN APP.APPOINTMENT a ON c.APPT_ID = a.APPT_ID "
                + "LEFT JOIN APP.STUDENT s ON a.STUDENT_ID = s.STUDENT_ID "
                + "ORDER BY mc.MED_CERT_ID DESC";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map row = new HashMap();
                String ref = String.valueOf(rs.getObject("MED_CERT_ID"));
                Object daysObj = rs.getObject("MED_CERT_DAYS");
                String duration = daysObj != null ? daysObj.toString() + " day(s)" : "-";
                String status = rs.getString("MED_CERT_STATUS");
                String issuer = rs.getString("MED_OFFICER_ID");

                row.put("ref", ref);
                row.put("mcId", ref);
                row.put("studentId", rs.getString("STUDENT_ID") != null ? rs.getString("STUDENT_ID") : "-");
                row.put("studentName", rs.getString("STUDENT_NAME") != null ? rs.getString("STUDENT_NAME") : "-");
                row.put("duration", duration);
                row.put("status", (status != null && !status.trim().isEmpty()) ? status : "Issued");
                row.put("issuer", (issuer != null && !issuer.trim().isEmpty()) ? issuer : "MO");
                list.add(row);
            }
        } catch (SQLException ignored) {
        }
        return list;
    }

    private void insertAuditLogSafe(Connection conn, String actorRole, String actorId, String actionText) {
        String sql = "INSERT INTO APP.AUDIT_LOG (ACTOR_ROLE, ACTOR_ID, ADMIN_ID, ACTION_TEXT) VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, actorRole);
            ps.setString(2, actorId);
            ps.setString(3, "admin".equalsIgnoreCase(actorRole) ? actorId : null);
            ps.setString(4, actionText);
            ps.executeUpdate();
        } catch (SQLException ignored) {
        }
    }

    private int countRowsSafe(Connection conn, String sql) {
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException ignored) {
            return 0;
        }
    }

    private List loadAuditLogsSafe(Connection conn) {
        List list = new ArrayList();
        String sql = "SELECT LOG_ID, CREATED_AT, ACTION_TEXT, ACTOR_ID, ACTOR_ROLE "
                + "FROM APP.AUDIT_LOG ORDER BY LOG_ID DESC";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map row = new HashMap();
                row.put("logId", String.valueOf(rs.getObject("LOG_ID")));
                Object ts = rs.getObject("CREATED_AT");
                row.put("timestamp", ts != null ? ts.toString() : "-");
                row.put("action", rs.getString("ACTION_TEXT") != null ? rs.getString("ACTION_TEXT") : "-");
                String actorId = rs.getString("ACTOR_ID");
                String actorRole = rs.getString("ACTOR_ROLE");
                String actor = (actorId != null && actorRole != null)
                        ? actorRole.toUpperCase() + " (" + actorId + ")"
                        : (actorId != null ? actorId : "-");
                row.put("user", actor);
                list.add(row);
            }
        } catch (SQLException ignored) {
        }
        return list;
    }

    private String trimOrNull(String val) {
        if (val == null) {
            return null;
        }
        String t = val.trim();
        return t.isEmpty() ? null : t;
    }
    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
