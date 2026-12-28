package bean;

import java.io.Serializable;

public class ConsultationBean implements Serializable {
    private int consultId;
    private String studentId;
    private String moId;
    private String symptoms;
    private String diagnosis;
    private String notes;
    private String consultDate;

    public int getConsultId() { return consultId; }
    public void setConsultId(int consultId) { this.consultId = consultId; }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }

    public String getMoId() { return moId; }
    public void setMoId(String moId) { this.moId = moId; }

    public String getSymptoms() { return symptoms; }
    public void setSymptoms(String symptoms) { this.symptoms = symptoms; }

    public String getDiagnosis() { return diagnosis; }
    public void setDiagnosis(String diagnosis) { this.diagnosis = diagnosis; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public String getConsultDate() { return consultDate; }
    public void setConsultDate(String consultDate) { this.consultDate = consultDate; }
}