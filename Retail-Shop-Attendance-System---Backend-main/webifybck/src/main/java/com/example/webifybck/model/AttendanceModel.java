package com.example.webifybck.model;

import java.time.LocalDate;
import java.time.LocalTime;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

import lombok.Data;

@Data
@Document(collection = "attendance")
public class AttendanceModel {
    
    @Id
    private String id;
    private String staffid;
    private String name;
    private LocalDate date = LocalDate.now();
    private LocalTime time = LocalTime.now();
    private double latitude;
private double longitude;
private String ip_address;

private String status = "Absent";

    public LocalDate getDate() {
        return date;
    }

    public void setDate(LocalDate date) {
        this.date = date;
    }

   

    // Constructors
    public AttendanceModel() {}

    public AttendanceModel(String id, String name, String status) {
        this.id = id;
        this.name = name;
        this.status = status;
    }
    
    
    // Getters and Setters
    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}
