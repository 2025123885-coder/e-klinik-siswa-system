package dao;

import bean.MedicineBean;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class MedicineDao {

    public List<MedicineBean> getAllMedicines() throws SQLException, ClassNotFoundException {
        List<MedicineBean> list = new ArrayList<MedicineBean>();
        String sql = "SELECT med_id, code, name, stock, unit FROM medicines ORDER BY name ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                MedicineBean b = new MedicineBean();
                b.setMedId(rs.getInt("med_id"));
                b.setCode(rs.getString("code"));
                b.setName(rs.getString("name"));
                b.setStock(rs.getInt("stock"));
                b.setUnit(rs.getString("unit"));
                list.add(b);
            }
        }
        return list;
    }
}