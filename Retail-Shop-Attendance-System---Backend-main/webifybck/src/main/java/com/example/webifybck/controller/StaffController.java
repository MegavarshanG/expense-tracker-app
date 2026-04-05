package com.example.webifybck.controller;

import java.util.*;

import org.springframework.beans.factory.annotation.Autowired;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.example.webifybck.model.Staff;
import com.example.webifybck.repository.StaffRepository;



@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*") // Allow frontend access
public class StaffController {

    @Autowired
    private StaffRepository staffRepository;

    // Get all staff
    @GetMapping("/all/staff")
    public List<Staff> getAllStaff() {
        System.out.println("Fetching staff list...");
        return staffRepository.findAll();
    }

    // Get staff by ID
    @GetMapping("/staff/{id}")
    public Optional<Staff> getStaffById(@PathVariable String id) {
        System.out.println("id fetching..."+id);
        return staffRepository.findById(id);
    }

    // Add new staff
    @PostMapping("/staff")
    public Staff addStaff(@RequestBody Staff staff) {
        System.out.println("Staff Added");
        return staffRepository.save(staff);
    }

    // Delete staff by ID
    @DeleteMapping("/staff/{id}")
    public String deleteStaff(@PathVariable String id) {
        staffRepository.deleteById(id);
        return "Staff with ID " + id + " has been deleted.";
    }


    @PostMapping("/stafflogin")
public ResponseEntity<Integer> loginAdmin(@RequestBody Map<String, String> credentials) {
    System.out.println("Staff login attempt");

    String name = credentials.get("username");
    String password = credentials.get("password");

    List<Staff> staff = staffRepository.findAll();

    for (Staff admin : staff) {
        if (admin.getId().equals(name) && admin.getPassword().equals(password)) {
            System.out.println("sus");
            return ResponseEntity.ok(200); // Return 200 on successful login
        }
    }
    return ResponseEntity.status(404).body(404); // Return 404 if credentials don't match
}
        

}
