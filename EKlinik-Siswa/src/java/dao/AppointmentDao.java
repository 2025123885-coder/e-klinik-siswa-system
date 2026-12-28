package dao;

import bean.AppointmentBean;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class AppointmentDao {

    public List<AppointmentBean> getAllAppointments() throws SQLException, ClassNotFoundException {
        List<AppointmentBean> list = new ArrayList<AppointmentBean>();
        String sql = "SELECT appt_id, student_id, student_name, reason, appt_date, status FROM appointments ORDER BY appt_id DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                AppointmentBean b = new AppointmentBean();
                b.setApptId(rs.getInt("appt_id"));
                b.setStudentId(rs.getString("student_id"));
                b.setStudentName(rs.getString("student_name"));
                b.setReason(rs.getString("reason"));
                b.setApptDate(rs.getString("appt_date"));
                b.setStatus(rs.getString("status"));
                list.add(b);
            }
        }
        return list;
    }

    public boolean cancelAppointment(int apptId) throws SQLException, ClassNotFoundException {
        String sql = "DELETE FROM appointments WHERE appt_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, apptId);
            return ps.executeUpdate() > 0;
        }
    }
}