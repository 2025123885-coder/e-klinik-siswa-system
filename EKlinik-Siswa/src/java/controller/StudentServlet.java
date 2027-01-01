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
import java.sql.Timestamp;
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
 * @author Admin
 */
public class StudentServlet extends HttpServlet {

    private static final String DB_URL = "jdbc:derby://localhost:1527/eklinik";
    private static final String DB_USER = "app";
    private static final String DB_PASS = "app";

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        String role = session != null ? (String) session.getAttribute("role") : null;
        String userId = session != null ? (String) session.getAttribute("userId") : null;

        if (session == null || !"student".equalsIgnoreCase(role) || userId == null || userId.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String tab = request.getParameter("tab");
        if (tab == null || tab.trim().isEmpty()) {
            tab = "overview";
        }

        String action = request.getParameter("action");
        String studentId = userId.trim();

        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
                if ("POST".equalsIgnoreCase(request.getMethod()) && action != null) {
                    if ("bookAppointment".equals(action)) {
                        handleBookAppointment(conn, request, studentId);
                    } else if ("cancelAppointment".equals(action)) {
                        handleCancelAppointment(conn, request, studentId);
                    }
                }
                loadStudentData(conn, request, studentId);
            }
        } catch (ClassNotFoundException e) {
            request.setAttribute("errorMessage", "Derby JDBC driver not found.");
        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Database error: " + e.getMessage());
        }

        if ("appointments".equals(tab)) {
            request.getRequestDispatcher("student_appointments.jsp").forward(request, response);
        } else if ("history".equals(tab)) {
            request.getRequestDispatcher("student_history.jsp").forward(request, response);
        } else if ("mc".equals(tab)) {
            request.getRequestDispatcher("student_mc.jsp").forward(request, response);
        } else if ("archive".equals(tab)) {
            request.getRequestDispatcher("student_archive.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("student_overview.jsp").forward(request, response);
        }
    }

    private void handleBookAppointment(Connection conn, HttpServletRequest request, String studentId) {
        String reason = request.getParameter("reason");
        String dateTime = request.getParameter("apptDate");
        if (dateTime == null || dateTime.trim().isEmpty()) {
            dateTime = request.getParameter("appointmentDate");
        }

        if (reason == null || reason.trim().isEmpty() || dateTime == null || dateTime.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Please fill in both Reason for Visit and Date & Time.");
            return;
        }

        Timestamp ts = parseTimestampSafe(dateTime.trim());

        String sqlWithAdmin = "INSERT INTO APP.APPOINTMENT "
                + "(STUDENT_ID, ADMIN_ID, APPT_REASON, APPT_DATE, APPT_IS_WALK_IN, APPT_STATUS, APPT_CHECKIN_TIME) "
                + "VALUES (?, ?, ?, ?, 0, 'Pending', NULL)";

        boolean inserted = false;
        try (PreparedStatement ps = conn.prepareStatement(sqlWithAdmin)) {
            ps.setString(1, studentId);
            ps.setString(2, "ADM-01");
            ps.setString(3, reason.trim());
            if (ts != null) {
                ps.setTimestamp(4, ts);
            } else {
                ps.setString(4, dateTime.trim());
            }
            ps.executeUpdate();
            inserted = true;
        } catch (SQLException firstErr) {
            String sqlNoAdmin = "INSERT INTO APP.APPOINTMENT "
                    + "(STUDENT_ID, APPT_REASON, APPT_DATE, APPT_IS_WALK_IN, APPT_STATUS, APPT_CHECKIN_TIME) "
                    + "VALUES (?, ?, ?, 0, 'Pending', NULL)";
            try (PreparedStatement ps = conn.prepareStatement(sqlNoAdmin)) {
                ps.setString(1, studentId);
                ps.setString(2, reason.trim());
                if (ts != null) {
                    ps.setTimestamp(3, ts);
                } else {
                    ps.setString(3, dateTime.trim());
                }
                ps.executeUpdate();
                inserted = true;
            } catch (SQLException secondErr) {
                request.setAttribute("errorMessage", "Booking failed: " + secondErr.getMessage());
            }
        }

        if (inserted) {
            insertAuditLogSafe(conn, "student", studentId, "Booked appointment: " + reason.trim());
            request.setAttribute("notice", "Appointment booked successfully.");
        }
    }

    private void handleCancelAppointment(Connection conn, HttpServletRequest request, String studentId) {
        String apptIdStr = trimOrNull(request.getParameter("apptId"));
        if (apptIdStr == null) {
            request.setAttribute("errorMessage", "Invalid appointment ID.");
            return;
        }

        String sql = "UPDATE APP.APPOINTMENT "
                + "SET APPT_STATUS = 'Cancelled' "
                + "WHERE APPT_ID = ? AND STUDENT_ID = ? AND APPT_STATUS = 'Pending'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            setIdParam(ps, 1, apptIdStr);
            ps.setString(2, studentId);
            int updated = ps.executeUpdate();
            if (updated > 0) {
                insertAuditLogSafe(conn, "student", studentId, "Cancelled appointment #" + apptIdStr);
                request.setAttribute("notice", "Appointment #" + apptIdStr + " has been cancelled.");
            } else {
                request.setAttribute("errorMessage", "Unable to cancel appointment (only Pending appointments can be cancelled).");
            }
        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Failed to cancel appointment: " + e.getMessage());
        }
    }

    private Timestamp parseTimestampSafe(String raw) {
        try {
            String normalized = raw.replace("T", " ");
            if (normalized.length() == 16) {
                normalized = normalized + ":00";
            }
            return Timestamp.valueOf(normalized);
        } catch (IllegalArgumentException ignored) {
            return null;
        }
    }

    private void loadStudentData(Connection conn, HttpServletRequest request, String studentId) throws SQLException {
        List appointments = new ArrayList();
        int upcoming = 0;

        String sql = "SELECT APPT_ID, APPT_REASON, APPT_DATE, APPT_STATUS FROM APP.APPOINTMENT "
                + "WHERE STUDENT_ID = ? ORDER BY APPT_ID DESC";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map row = new HashMap();
                    String apptId = String.valueOf(rs.getObject("APPT_ID"));
                    Object rawDate = rs.getObject("APPT_DATE");
                    String apptDate = rawDate != null ? rawDate.toString() : "-";
                    String status = rs.getString("APPT_STATUS");

                    row.put("apptId", apptId);
                    row.put("id", apptId);
                    row.put("reason", rs.getString("APPT_REASON"));
                    row.put("apptDate", apptDate);
                    row.put("date", apptDate);
                    row.put("status", status != null ? status : "Pending");

                    if (!"Cancelled".equalsIgnoreCase(status) && !"Completed".equalsIgnoreCase(status)) {
                        upcoming++;
                    }
                    appointments.add(row);
                }
            }
        }

        List historyRecords = new ArrayList();
        String histSql = "SELECT c.CONSULTATION_ID, c.MED_OFFICER_ID, c.DIAGNOSIS_NOTES, a.APPT_DATE "
                + "FROM APP.CONSULTATION c "
                + "JOIN APP.APPOINTMENT a ON c.APPT_ID = a.APPT_ID "
                + "WHERE a.STUDENT_ID = ? ORDER BY c.CONSULTATION_ID DESC";
        try (PreparedStatement ps = conn.prepareStatement(histSql)) {
            ps.setString(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map row = new HashMap();
                    Object dt = rs.getObject("APPT_DATE");
                    row.put("date", dt != null ? dt.toString() : "-");
                    row.put("officerId", rs.getString("MED_OFFICER_ID") != null ? rs.getString("MED_OFFICER_ID") : "MO");
                    row.put("diagnosis", rs.getString("DIAGNOSIS_NOTES") != null ? rs.getString("DIAGNOSIS_NOTES") : "-");
                    row.put("notes", "Consultation #" + rs.getObject("CONSULTATION_ID"));
                    historyRecords.add(row);
                }
            }
        } catch (SQLException ignored) {
        }

        int activeMcDays = 0;
        String mcSql = "SELECT mc.MED_CERT_DAYS "
                + "FROM APP.MEDICAL_CERTIFICATE mc "
                + "JOIN APP.CONSULTATION c ON mc.CONSULTATION_ID = c.CONSULTATION_ID "
                + "JOIN APP.APPOINTMENT a ON c.APPT_ID = a.APPT_ID "
                + "WHERE a.STUDENT_ID = ? "
                + "ORDER BY mc.MED_CERT_ID DESC "
                + "FETCH FIRST 1 ROW ONLY";
        try (PreparedStatement ps = conn.prepareStatement(mcSql)) {
            ps.setString(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    activeMcDays = rs.getInt(1);
                }
            }
        } catch (SQLException ignored) {
        }

        int archived = 0;
        String archSql = "SELECT STUDENT_IS_ARCHIVED FROM APP.STUDENT WHERE STUDENT_ID = ?";
        try (PreparedStatement ps = conn.prepareStatement(archSql)) {
            ps.setString(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    archived = rs.getInt("STUDENT_IS_ARCHIVED");
                }
            }
        } catch (SQLException ignored) {
        }

        request.setAttribute("appointments", appointments);
        request.setAttribute("upcomingAppointments", upcoming);
        request.setAttribute("historyRecords", historyRecords);
        request.setAttribute("activeMcDays", activeMcDays);
        request.setAttribute("archived", archived);
        request.setAttribute("archiveStatus", archived == 1 ? "Archived" : "Active Student");
        request.setAttribute("totalVisits", historyRecords.size());
        request.setAttribute("patientsAhead", upcoming);
        request.setAttribute("estimatedWaitMins", upcoming * 15);
    }

    private void setIdParam(PreparedStatement ps, int index, String val) throws SQLException {
        try {
            ps.setInt(index, Integer.parseInt(val));
        } catch (NumberFormatException e) {
            ps.setString(index, val);
        }
    }

    private String trimOrNull(String val) {
        if (val == null) {
            return null;
        }
        String t = val.trim();
        return t.isEmpty() ? null : t;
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