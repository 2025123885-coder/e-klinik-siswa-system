package dao;

import bean.UserBean;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import util.DBConnection;

public class RegisterDao {

   public boolean registerStudent(UserBean user) throws SQLException, ClassNotFoundException {
        String sql = "INSERT INTO APP.STUDENT (STUDENT_ID, STUDENT_NAME, STUDENT_EMAIL, STUDENT_PASSWORD) VALUES (?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, user.getMatricNo());
            ps.setString(2, user.getName());
            ps.setString(3, user.getEmail());
            ps.setString(4, user.getPassword());
            return ps.executeUpdate() > 0;
        }
    }
}