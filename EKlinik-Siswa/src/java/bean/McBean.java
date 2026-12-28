package bean;

import java.io.Serializable;

public class McBean implements Serializable {
    private int mcId;
    private String studentId;
    private String moId;
    private String startDate;
    private String endDate;
    private int days;
    private String status;

    public int getMcId() { return mcId; }
    public void setMcId(int mcId) { this.mcId = mcId; }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }

    public String getMoId() { return moId; }
    public void setMoId(String moId) { this.moId = moId; }

    public String getStartDate() { return startDate; }
    public void setStartDate(String startDate) { this.startDate = startDate; }

    public String getEndDate() { return endDate; }
    public void setEndDate(String endDate) { this.endDate = endDate; }

    public int getDays() { return days; }
    public void setDays(int days) { this.days = days; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}