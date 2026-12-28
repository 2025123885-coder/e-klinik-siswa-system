package bean;

import java.io.Serializable;

public class MedicineBean implements Serializable {
    private int medId;
    private String code;
    private String name;
    private int stock;
    private String unit;

    public int getMedId() { return medId; }
    public void setMedId(int medId) { this.medId = medId; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }

    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }
}