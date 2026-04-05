package com.example.webifybck.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.example.webifybck.model.AttendanceModel;
import com.example.webifybck.repository.AttendanceRepository;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.YearMonth;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;


@RestController
@RequestMapping("/api/attendance")
@CrossOrigin(origins = "*")
public class AttendanceController {

    @Autowired
    private AttendanceRepository attendanceRepository;

    // Get all attendance records
    @GetMapping("/all")
    public List<AttendanceModel> getAllAttendance() {
        System.out.println("fetch at sec...");
        return attendanceRepository.findAll();
    }

    // Submit attendance records
    @PostMapping("/submit")
public ResponseEntity<String> submitAttendance(@RequestBody List<AttendanceModel> attendanceList) {
    System.out.println("Submitting all at........"+attendanceList);
    for (AttendanceModel attendance : attendanceList) {
        // Check if an existing record matches staffid and date
        Optional<AttendanceModel> existingAttendance = attendanceRepository.findByStaffidAndDate(attendance.getStaffid(), attendance.getDate());
        System.out.println("is error");
        System.out.println(existingAttendance);
        if (existingAttendance.isPresent()) {
            // Update existing record
            AttendanceModel updateAttendance = existingAttendance.get();
            updateAttendance.setTime(LocalTime.now());
            updateAttendance.setLatitude(attendance.getLatitude());
            updateAttendance.setLongitude(attendance.getLongitude());
            updateAttendance.setStatus(attendance.getStatus());
            attendanceRepository.save(updateAttendance);
        } else {
            // Insert new record
            attendance.setTime(LocalTime.now());
            attendanceRepository.save(attendance);
        }
    }
    return ResponseEntity.ok("Attendance submitted successfully");
}


@PostMapping("/submit/{id}")
public ResponseEntity<String> submitAttendance(@RequestBody AttendanceModel attendance) {
    System.out.println("User marked attendance");

    // Check if a record with the same staffId and date already exists
    boolean exists = attendanceRepository.existsByStaffidAndDate(attendance.getStaffid(), attendance.getDate());

    if (exists) {
        System.out.println("Attendance already marked for today.");
        return ResponseEntity.status(HttpStatus.CONFLICT).body("Attendance already submitted for today.");
    }

    // If not, store the new attendance record
    attendanceRepository.save(attendance);
    return ResponseEntity.ok("Attendance submitted successfully");
}


@GetMapping("/staffworks/{id}")
public Map<String, Integer> getWorks(@PathVariable String id) {
    // Fetch all attendance records for the given staff ID
    System.out.println("Days fetching........." + id);
    List<AttendanceModel> records = attendanceRepository.findAllByStaffid(id);

    // If no record found, return default values
    if (records.isEmpty()) {
        return Map.of(
            "Total Days", 0,
            "Total Absent Days", 0,
            "Absent Days in Current Month", 0
        );
    }

    int totalDays = records.size();
    int absentDays = (int) records.stream()
                                  .filter(record -> record.getStatus().equalsIgnoreCase("Absent"))
                                  .count();

    // Get first and last date of current month
    YearMonth currentMonth = YearMonth.now();
    LocalDate startOfMonth = currentMonth.atDay(1);
    LocalDate endOfMonth = currentMonth.atEndOfMonth();

    int absentCurrentMonth = (int) records.stream()
        .filter(record -> record.getStatus().equalsIgnoreCase("Absent")
                && !record.getDate().isBefore(startOfMonth)
                && !record.getDate().isAfter(endOfMonth))
        .count();

    return Map.of(
        "Total Days", totalDays,
        "Total Absent Days", absentDays,
        "Absent Days in Current Month", absentCurrentMonth
    );
}


    @GetMapping("/check")
    public ResponseEntity<Map<String, String>> checkAttendance(
            @RequestParam String staffId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        
        // Find the attendance record for the given staff ID and date
        Optional<AttendanceModel> record = attendanceRepository.findByIdAndDate(staffId, date);

        // If no record is found, assume Absent
        String status = record.map(AttendanceModel::getStatus).orElse("Nill");

        Map<String, String> response = Map.of(
                "staffId", staffId,
                "date", date.toString(),
                "status", status
        );

        return ResponseEntity.ok(response);
    }

    @GetMapping("/absentees")
public ResponseEntity<List<String>> getAbsentees(@RequestParam("date") String date) {
    LocalDate localDate = LocalDate.parse(date); // Convert String to LocalDate
    List<AttendanceModel> attendanceList = attendanceRepository.findByDate(localDate);
    
    // Extract names of absent staff
    List<String> absentees = attendanceList.stream()
                                           .filter(att -> "Absent".equalsIgnoreCase(att.getStatus()))
                                           .map(AttendanceModel::getName)
                                           .collect(Collectors.toList());

    return ResponseEntity.ok(absentees);
}

}

