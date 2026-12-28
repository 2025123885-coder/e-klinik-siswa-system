/*
- To change this license header, choose License Headers in Project Properties.
- To change this template file, choose Tools | Templates
- and open the template in the editor.
 */
package controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 *
- @author Admin
 */
public class MoServlet extends HttpServlet {

    private static final String DB_URL = "jdbc:derby://localhost:1527/eklinik";
    private static final String DB_USER = "app";
    private static final String DB_PASS = "app";

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        String role = session != null ? (String) session.getAttribute("role") : null;
        if (session == null || !"mo".equalsIgnoreCase(role)) {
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
                    handlePostAction(conn, request, action);
                }
                loadMoData(conn, request, tab);
            }
        } catch (ClassNotFoundException e) {
            request.setAttribute("errorMessage", "Derby JDBC driver not found.");
        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Database error: " + e.getMessage());
        }

        if ("queue".equals(tab)) {
            request.getRequestDispatcher("mo_queue.jsp").forward(request, response);
        } else if ("diagnoses".equals(tab)) {
            request.getRequestDispatcher("mo_diagnoses.jsp").forward(request, response);
        } else if ("mc".equals(tab)) {
            request.getRequestDispatcher("mo_mc.jsp").forward(request, response);
        } else if ("archive".equals(tab)) {
            request.getRequestDispatcher("mo_archive.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("mo_overview.jsp").forward(request, response);
        }
    }

    private void handlePostAction(Connection conn, HttpServletRequest request, String action) {
        HttpSession session = request.getSession(false);
        String moId = (session != null && session.getAttribute("userId") != null)
                ? session.getAttribute("userId").toString() : "MO-01";

        if ("callPatient".equals(action)) {
            String apptIdStr = trimOrNull(request.getParameter("apptId"));
            if (apptIdStr == null) {
                request.setAttribute("errorMessage", "Invalid appointment ID.");
                return;
            }
            String sql = "UPDATE APP.APPOINTMENT "
                    + "SET APPT_STATUS = 'In Consultation', "
                    + "APPT_CHECKIN_TIME = COALESCE(APPT_CHECKIN_TIME, CURRENT_TIMESTAMP) "
                    + "WHERE APPT_ID = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                setIdParam(ps, 1, apptIdStr);
                int updated = ps.executeUpdate();
                if (updated > 0) {
                    insertAuditLogSafe(conn, "mo", moId, "Called appointment #" + apptIdStr);
                    request.setAttribute("notice", "Called appointment #" + apptIdStr + ".");
                } else {
                    request.setAttribute("errorMessage", "Appointment not found.");
                }
            } catch (SQLException e) {
                request.setAttribute("errorMessage", "Failed to update queue: " + e.getMessage());
            }
        } else if ("saveDiagnosis".equals(action)) {
            String apptIdStr = trimOrNull(request.getParameter("appointmentId"));
            if (apptIdStr == null) {
                apptIdStr = trimOrNull(request.getParameter("apptId"));
            }
            String diagnosis = trimOrNull(request.getParameter("diagnosis"));
            String notes = trimOrNull(request.getParameter("notes"));
            if (notes == null) {
                notes = diagnosis;
            }
            String medIdStr = trimOrNull(request.getParameter("medicineId"));
            String qtyStr = request.getParameter("quantity");

            if (apptIdStr == null || diagnosis == null) {
                request.setAttribute("errorMessage", "Please select an appointment and enter diagnosis notes.");
                return;
            }

            int qty = 0;
            try {
                qty = Math.max(0, Integer.parseInt(qtyStr));
            } catch (NumberFormatException ignored) {
            }

            try {
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE APP.APPOINTMENT SET APPT_STATUS = 'Completed' WHERE APPT_ID = ?")) {
                    setIdParam(ps, 1, apptIdStr);
                    ps.executeUpdate();
                }

                String consSql = "INSERT INTO APP.CONSULTATION "
                        + "(APPT_ID, MED_OFFICER_ID, CONSULTATION_DIAGNOSIS, CONSULTATION_NOTES) "
                        + "VALUES (?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(consSql)) {
                    setIdParam(ps, 1, apptIdStr);
                    ps.setString(2, moId);
                    ps.setString(3, diagnosis);
                    ps.setString(4, notes);
                    ps.executeUpdate();
                }

                if (medIdStr != null && qty > 0) {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE APP.MEDICINE SET MEDICINE_STOCK_QUANTITY = CASE WHEN MEDICINE_STOCK_QUANTITY - ? < 0 THEN 0 ELSE MEDICINE_STOCK_QUANTITY - ? END WHERE MEDICINE_ID = ?")) {
                        ps.setInt(1, qty);
                        ps.setInt(2, qty);
                        setIdParam(ps, 3, medIdStr);
                        ps.executeUpdate();
                    }
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO APP.PRESCRIPTION (APPT_ID, MEDICINE_ID, QUANTITY_DISPENSED) VALUES (?, ?, ?)")) {
                        setIdParam(ps, 1, apptIdStr);
                        setIdParam(ps, 2, medIdStr);
                        ps.setInt(3, qty);
                        ps.executeUpdate();
                    }
                }

                insertAuditLogSafe(conn, "mo", moId, "Saved diagnosis for appointment #" + apptIdStr);
                request.setAttribute("notice", "Diagnosis record saved for appointment #" + apptIdStr + ".");
            } catch (SQLException e) {
                request.setAttribute("errorMessage", "Failed to save diagnosis: " + e.getMessage());
            }
        } else if ("saveReferral".equals(action) || "referPatient".equals(action)) {
            String studentId = trimOrNull(request.getParameter("studentId"));
            String notes = trimOrNull(request.getParameter("notes"));
            if (notes == null) {
                notes = trimOrNull(request.getParameter("reason"));
            }
            String unit = trimOrNull(request.getParameter("specialistUnit"));

            if (studentId == null || notes == null) {
                request.setAttribute("errorMessage", "Please select a student and enter referral notes.");
                return;
            }

            String sql = "INSERT INTO APP.REFERRAL (STUDENT_ID, SPECIALIST_UNIT, REFERRAL_NOTES) VALUES (?, ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, studentId);
                ps.setString(2, unit != null ? unit : "Specialist Clinic");
                ps.setString(3, notes);
                ps.executeUpdate();
                insertAuditLogSafe(conn, "mo", moId, "Created referral for student " + studentId);
                request.setAttribute("notice", "Referral note saved for student " + studentId + ".");
            } catch (SQLException e) {
                request.setAttribute("errorMessage", "Referral table not ready / save failed: " + e.getMessage());
            }
        } else if ("issueMc".equals(action)) {
            String consultationIdStr = trimOrNull(request.getParameter("consultationId"));
            if (consultationIdStr == null) {
                consultationIdStr = trimOrNull(request.getParameter("apptId"));
            }
            String daysStr = request.getParameter("mcDays");
            if (daysStr == null || daysStr.trim().isEmpty()) {
                daysStr = request.getParameter("days");
            }
            if (consultationIdStr == null) {
                request.setAttribute("errorMessage", "Please select a consultation record.");
                return;
            }
            int days = 1;
            try {
                days = Math.max(1, Integer.parseInt(daysStr));
            } catch (NumberFormatException ignored) {
            }

            LocalDate startLocal = LocalDate.now();
            Date startDate = Date.valueOf(startLocal);
            Date endDate = Date.valueOf(startLocal.plusDays(days - 1));

            String sqlWithDates = "INSERT INTO APP.MEDICAL_CERTIFICATE "
                    + "(CONSULTATION_ID, MED_CERT_START_DATE, MED_CERT_END_DATE, MED_CERT_DAYS, MED_CERT_STATUS) "
                    + "VALUES (?, ?, ?, ?, 'Issued')";
            String sqlFallback = "INSERT INTO APP.MEDICAL_CERTIFICATE "
                    + "(CONSULTATION_ID, MED_CERT_DAYS, MED_CERT_STATUS) VALUES (?, ?, 'Issued')";

            try (PreparedStatement ps = conn.prepareStatement(sqlWithDates)) {
                setIdParam(ps, 1, consultationIdStr);
                ps.setDate(2, startDate);
                ps.setDate(3, endDate);
                ps.setInt(4, days);
                ps.executeUpdate();
                insertAuditLogSafe(conn, "mo", moId, "Issued " + days + "-day MC for consultation #" + consultationIdStr);
                request.setAttribute("notice", "Issued " + days + "-day MC for #" + consultationIdStr + ".");
            } catch (SQLException firstErr) {
                try (PreparedStatement ps = conn.prepareStatement(sqlFallback)) {
                    setIdParam(ps, 1, consultationIdStr);
                    ps.setInt(2, days);
                    ps.executeUpdate();
                    insertAuditLogSafe(conn, "mo", moId, "Issued " + days + "-day MC for consultation #" + consultationIdStr);
                    request.setAttribute("notice", "Issued " + days + "-day MC for #" + consultationIdStr + ".");
                } catch (SQLException secondErr) {
                    request.setAttribute("errorMessage", "Failed to issue MC: " + secondErr.getMessage());
                }
            }
        }
    }

    private void loadMoData(Connection conn, HttpServletRequest request, String tab) {
        List students = new ArrayList();
        List archiveRecords = new ArrayList();
        String stuSql = "SELECT STUDENT_ID, STUDENT_NAME, STUDENT_MATRIC_NO, STUDENT_GRADUATION_YEAR, STUDENT_IS_ARCHIVED "
                + "FROM APP.STUDENT ORDER BY STUDENT_ID";
        try (PreparedStatement ps = conn.prepareStatement(stuSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int isArch = rs.getInt("STUDENT_IS_ARCHIVED");
                Map row = new HashMap();
                row.put("studentId", rs.getString("STUDENT_ID"));
                row.put("name", rs.getString("STUDENT_NAME"));
                row.put("matricNo", rs.getString("STUDENT_MATRIC_NO"));
                Object gy = rs.getObject("STUDENT_GRADUATION_YEAR");
                row.put("gradYear", gy != null ? gy.toString() : "-");
                row.put("archived", String.valueOf(isArch));
                students.add(row);
                if (isArch == 1) {
                    archiveRecords.add(row);
                }
            }
        } catch (SQLException ignored) {
        }
        request.setAttribute("students", students);
        request.setAttribute("archiveRecords", archiveRecords);

        List appointments = new ArrayList();
        List queueConsultations = new ArrayList();
        int pendingCount = 0;
        String apptSql = "SELECT a.APPT_ID, a.STUDENT_ID, s.STUDENT_NAME, a.APPT_REASON, a.APPT_DATE, a.APPT_STATUS "
                + "FROM APP.APPOINTMENT a LEFT JOIN APP.STUDENT s ON a.STUDENT_ID = s.STUDENT_ID "
                + "ORDER BY a.APPT_ID DESC";
        try (PreparedStatement ps = conn.prepareStatement(apptSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String status = rs.getString("APPT_STATUS");
                if (status == null || status.trim().isEmpty()) {
                    status = "Pending";
                }
                if (!"Completed".equalsIgnoreCase(status) && !"Cancelled".equalsIgnoreCase(status)) {
                    pendingCount++;
                }
                Map row = new HashMap();
                String id = String.valueOf(rs.getObject("APPT_ID"));
                Object apptDateObj = rs.getObject("APPT_DATE");
                row.put("apptId", id);
                row.put("id", id);
                row.put("studentId", rs.getString("STUDENT_ID"));
                row.put("studentName", rs.getString("STUDENT_NAME"));
                row.put("reason", rs.getString("APPT_REASON"));
                row.put("apptDate", apptDateObj != null ? apptDateObj.toString() : "");
                row.put("status", status);
                appointments.add(row);
                if (!"Cancelled".equalsIgnoreCase(status)) {
                    queueConsultations.add(row);
                }
            }
        } catch (SQLException ignored) {
        }
        request.setAttribute("appointments", appointments);
        request.setAttribute("queueList", appointments);
        request.setAttribute("walkInQueue", pendingCount);
        request.setAttribute("pendingDiagnoses", pendingCount);
        request.setAttribute("totalVisits", appointments.size());

        List medicines = new ArrayList();
        String medSql = "SELECT MEDICINE_ID, MEDICINE_NAME, MEDICINE_STOCK_QUANTITY FROM APP.MEDICINE ORDER BY MEDICINE_NAME";
        try (PreparedStatement ps = conn.prepareStatement(medSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map row = new HashMap();
                row.put("id", String.valueOf(rs.getObject("MEDICINE_ID")));
                row.put("name", rs.getString("MEDICINE_NAME"));
                row.put("stock", String.valueOf(rs.getInt("MEDICINE_STOCK_QUANTITY")));
                medicines.add(row);
            }
        } catch (SQLException ignored) {
        }
        request.setAttribute("medicines", medicines);

        if ("mc".equals(tab)) {
            List consultations = loadConsultationsSafe(conn);
            request.setAttribute("consultations", !consultations.isEmpty() ? consultations : queueConsultations);
            request.setAttribute("mcRecords", loadMcRecordsSafe(conn));
        } else {
            request.setAttribute("consultations", queueConsultations);
        }
    }

    private List loadConsultationsSafe(Connection conn) {
        List list = new ArrayList();
        String sql = "SELECT c.CONSULTATION_ID, a.STUDENT_ID, c.CONSULTATION_DIAGNOSIS, c.CONSULTATION_NOTES "
                + "FROM APP.CONSULTATION c "
                + "LEFT JOIN APP.APPOINTMENT a ON c.APPT_ID = a.APPT_ID "
                + "ORDER BY c.CONSULTATION_ID DESC";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map row = new HashMap();
                String diag = rs.getString("CONSULTATION_DIAGNOSIS");
                String notes = rs.getString("CONSULTATION_NOTES");
                String displayDiag = (diag != null && !diag.trim().isEmpty())
                        ? diag
                        : (notes != null && !notes.trim().isEmpty() ? notes : "-");
                row.put("consultationId", String.valueOf(rs.getObject("CONSULTATION_ID")));
                row.put("studentId", rs.getString("STUDENT_ID") != null ? rs.getString("STUDENT_ID") : "-");
                row.put("diagnosis", displayDiag);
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

    private void setIdParam(PreparedStatement ps, int index, String val) throws SQLException {
        try {
            ps.setInt(index, Integer.parseInt(val));
        } catch (NumberFormatException e) {
            ps.setString(index, val);
        }
    }

    private void insertAuditLogSafe(Connection conn, String actorRole, String actorId, String actionText) {
        String sql = "INSERT INTO APP.AUDIT_LOG (ACTOR_ROLE, ACTOR_ID, ADMIN_ID, ACTION_TEXT) VALUES (?, ?, NULL, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, actorRole);
            ps.setString(2, actorId);
            ps.setString(3, actionText);
            ps.executeUpdate();
        } catch (SQLException ignored) {
        }
    }

    private String trimOrNull(String val) {
        if (val == null) {
            return null;
        }
        String t = val.trim();
        return t.isEmpty() ? null : t;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Short description";
    }
}