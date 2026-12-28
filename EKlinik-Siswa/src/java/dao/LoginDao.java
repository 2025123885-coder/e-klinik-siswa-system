package dao;

import bean.UserBean;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import util.DBConnection;

public class LoginDao {

    public UserBean authenticate(String username, String password) throws SQLException, ClassNotFoundException {
        String sql = "SELECT id, user_id, name, email, role, matric_no, grad_year FROM users WHERE (email = ? OR user_id = ? OR matric_no = ?) AND password = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, username);
            ps.setString(3, username);
            ps.setString(4, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    UserBean u = new UserBean();
                    u.setId(rs.getInt("id"));
                    u.setUserId(rs.getString("user_id"));
                    u.setName(rs.getString("name"));
                    u.setEmail(rs.getString("email"));
                    u.setRole(rs.getString("role"));
                    u.setMatricNo(rs.getString("matric_no"));
                    u.setGradYear(rs.getInt("grad_year"));
                    return u;
                }
            }
        }
        return null;
    }
}