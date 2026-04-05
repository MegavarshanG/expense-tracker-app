package com.example.webifybck.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
//import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.web.bind.annotation.*;
//import org.springframework.messaging.simp.SimpMessagingTemplate;
import com.example.webifybck.model.LeaveRequest;
import com.example.webifybck.repository.LeaveRequestRepository;
import com.example.webifybck.websocket.NotificationHandler;

import lombok.Data;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;


@Data
@RestController
@RequestMapping("/api/leave")
public class LeaveRequestController {
    
    @Autowired
    private LeaveRequestRepository leaveRequestRepository;

 

    // Submit a new leave request
    @PostMapping("/request")
    public ResponseEntity<String> submitLeaveRequest(@RequestBody Map<String, Object> request) {
        try {
            String staffId = (String) request.get("staffid");
            LocalDate startDate = LocalDate.parse((String) request.get("startDate"));
            LocalDate endDate = LocalDate.parse((String) request.get("endDate"));
            boolean isHalfDay = (Boolean) request.get("isHalfDay");
            String halfDayType = (String) request.get("halfDayType");
            String reason = (String) request.get("reason");

            LeaveRequest leaveRequest = new LeaveRequest(staffId, startDate, endDate, isHalfDay, halfDayType, reason, "Pending");
            leaveRequestRepository.save(leaveRequest);
            
            return ResponseEntity.ok("Leave request submitted successfully");
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error submitting leave request: " + e.getMessage());
        }
    }

   

    @GetMapping("/all")
    public ResponseEntity<List<LeaveRequest>> getAllLeaveRequests() {
        List<LeaveRequest> requests = leaveRequestRepository.findAll();
        return ResponseEntity.ok(requests);
    }

    @GetMapping("/{nId}")
public ResponseEntity<?> getLeaveRequests(@PathVariable("nId") String nId) {
    System.out.println("Fetching leave request for ID: " + nId);
    
    Optional<LeaveRequest> request = leaveRequestRepository.findById(nId);
    
    if (request.isPresent()) {
        return ResponseEntity.ok(request.get()); // Return the actual object
    } else {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Leave request not found");
    }
}


@PostMapping("/update")
public ResponseEntity<?> updateLeaveStatus(@RequestBody LeaveRequest leaveRequest) {
    System.out.println("Updating leave status for ID: " + leaveRequest.getId());

    Optional<LeaveRequest> request = leaveRequestRepository.findById(leaveRequest.getId());

    if (request.isPresent()) {
        LeaveRequest updatedRequest = request.get();
        updatedRequest.setStatus(leaveRequest.getStatus());
     
     

        leaveRequestRepository.save(updatedRequest);

        // Send notification
        try {
            NotificationHandler.sendNotification("Leave request updated for Staff ID: " + updatedRequest.getStaffId());
        } catch (IOException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Failed to send notification");
        }
       

        return ResponseEntity.ok("Leave status updated successfully");
    } else {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Leave request not found");
    }
}



    // Delete a single notification by ID
@DeleteMapping("/delete/{id}")
public ResponseEntity<String> deleteNotification(@PathVariable String id) {
    System.out.println(id);
    leaveRequestRepository.deleteById(id);
    return ResponseEntity.ok("Notification deleted successfully");
}

// Delete all notifications
@DeleteMapping("/clear-all")
public ResponseEntity<String> deleteAllNotifications() {
    leaveRequestRepository.deleteAll();
    return ResponseEntity.ok("All notifications cleared");
}

@GetMapping("/notifications/staffs/{id}")
public ResponseEntity<List<LeaveRequest>> getReponsedNotify(@PathVariable String id) {
    System.out.println("same started");
    List<LeaveRequest> leaveRequests = leaveRequestRepository.findByStaffId(id);

    // Filter only Approved or Rejected requests
    List<LeaveRequest> filteredRequests = leaveRequests.stream()
            .filter(request -> "Approved".equals(request.getStatus()) || "Rejected".equals(request.getStatus()))
            .collect(Collectors.toList());

    return ResponseEntity.ok(filteredRequests);
}



}
