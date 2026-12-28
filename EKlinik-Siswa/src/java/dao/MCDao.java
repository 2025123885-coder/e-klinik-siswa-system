package dao;

import bean.McBean;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class MCDao {

    public List<McBean> getAllMc() throws SQLException, ClassNotFoundException {
        List<McBean> list = new ArrayList<McBean>();
        String sql = "SELECT mc_id, student_id, mo_id, start_date, end_date, days, status FROM medical_certificates ORDER BY mc_id DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                McBean b = new McBean();
                b.setMcId(rs.getInt("mc_id"));
                b.setStudentId(rs.getString("student_id"));
                b.setMoId(rs.getString("mo_id"));
                b.setStartDate(rs.getString("start_date"));
                b.setEndDate(rs.getString("end_date"));
                b.setDays(rs.getInt("days"));
                b.setStatus(rs.getString("status"));
                list.add(b);
            }
        }
        return list;
    }
}