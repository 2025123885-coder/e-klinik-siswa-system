/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package bean;
import java.io.Serializable;
/**
 *
 * @author Admin
 */
public class UserBean implements Serializable{
    
    private int id;
    private String userId;
    private String name;
    private String email;
    private String role;
    private String matricNo;
    private int gradYear;
    private String password;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getMatricNo() { return matricNo; }
    public void setMatricNo(String matricNo) { this.matricNo = matricNo; }

    public int getGradYear() { return gradYear; }
    public void setGradYear(int gradYear) { this.gradYear = gradYear; }
    
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    
}


