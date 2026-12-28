package dao;

import bean.AuditLogBean;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class AuditLogDao {

    public void logAction(String actorId, String action, String details) throws SQLException, ClassNotFoundException {
        String sql = "INSERT INTO audit_logs (actor_id, action, details) VALUES (?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, actorId);
            ps.setString(2, action);
            ps.setString(3, details);
            ps.executeUpdate();
        }
    }

    public List<AuditLogBean> getRecentLogs() throws SQLException, ClassNotFoundException {
        List<AuditLogBean> list = new ArrayList<AuditLogBean>();
        String sql = "SELECT log_id, actor_id, action, details, created_at FROM audit_logs ORDER BY log_id DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                AuditLogBean b = new AuditLogBean();
                b.setLogId(rs.getInt("log_id"));
                b.setActorId(rs.getString("actor_id"));
                b.setAction(rs.getString("action"));
                b.setDetails(rs.getString("details"));
                b.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(b);
            }
        }
        return list;
    }
}