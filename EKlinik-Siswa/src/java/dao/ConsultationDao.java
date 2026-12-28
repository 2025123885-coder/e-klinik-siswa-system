package dao;

import bean.ConsultationBean;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class ConsultationDao {

    public List<ConsultationBean> getConsultationsByStudent(String studentId) throws SQLException, ClassNotFoundException {
        List<ConsultationBean> list = new ArrayList<ConsultationBean>();
        String sql = "SELECT consult_id, student_id, mo_id, symptoms, diagnosis, notes, consult_date FROM consultations WHERE student_id = ? ORDER BY consult_id DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ConsultationBean b = new ConsultationBean();
                    b.setConsultId(rs.getInt("consult_id"));
                    b.setStudentId(rs.getString("student_id"));
                    b.setMoId(rs.getString("mo_id"));
                    b.setSymptoms(rs.getString("symptoms"));
                    b.setDiagnosis(rs.getString("diagnosis"));
                    b.setNotes(rs.getString("notes"));
                    b.setConsultDate(rs.getString("consult_date"));
                    list.add(b);
                }
            }
        }
        return list;
    }
}