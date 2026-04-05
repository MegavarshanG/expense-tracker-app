package com.example.webifybck.model;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

import lombok.Data;

import java.time.LocalDate;

@Data
@Document(collection = "leave_requests")
public class LeaveRequest {
    
    @Id
    private String id;
    private String staffid;
    private LocalDate startDate;
    private LocalDate endDate;
    private boolean isHalfDay;
    private String halfDayType; // "Morning" or "Afternoon"
    private String reason;
    private String status;


    // Constructors
    public LeaveRequest() {}

    public LeaveRequest(String staffId, LocalDate startDate, LocalDate endDate, boolean isHalfDay, String halfDayType, String reason, String status) {
        this.staffid = staffId;
        this.startDate = startDate;
        this.endDate = endDate;
        this.isHalfDay = isHalfDay;
        this.halfDayType = halfDayType;
        this.reason = reason;
        this.status = status;
    }

    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getStaffId() { return staffid; }
    public void setStaffId(String staffId) { this.staffid = staffId; }

    public LocalDate getStartDate() { return startDate; }
    public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

    public LocalDate getEndDate() { return endDate; }
    public void setEndDate(LocalDate endDate) { this.endDate = endDate; }

    public boolean isHalfDay() { return isHalfDay; }
    public void setHalfDay(boolean halfDay) { isHalfDay = halfDay; }

    public String getHalfDayType() { return halfDayType; }
    public void setHalfDayType(String halfDayType) { this.halfDayType = halfDayType; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    
}
