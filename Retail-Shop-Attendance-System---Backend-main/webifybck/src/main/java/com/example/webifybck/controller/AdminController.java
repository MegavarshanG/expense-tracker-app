package com.example.webifybck.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import com.example.webifybck.model.Admin;
import com.example.webifybck.repository.AdminRepository;

import java.util.List;
import java.util.Map;


@RestController
@RequestMapping("/api/admins") // Base URL: http://localhost:8080/api/admins
@CrossOrigin(origins = "*") // Allow Flutter to communicate
public class AdminController {

    @Autowired
    private AdminRepository adminRepository;

    // Get all admins
    @PostMapping("/adminlogin")
public ResponseEntity<Integer> loginAdmin(@RequestBody Map<String, String> credentials) {
    System.out.println("Admin login attempt");

    String name = credentials.get("Name");
    String password = credentials.get("Password");

    List<Admin> admins = adminRepository.findAll();

    for (Admin admin : admins) {
        if (admin.getUsername().equals(name) && admin.getPassword().equals(password)) {
            return ResponseEntity.ok(200); // Return 200 on successful login
        }
    }
    return ResponseEntity.status(404).body(404); // Return 404 if credentials don't match
}



    // Register a new admin
   @PostMapping("/register")
    public ResponseEntity<String> registerAdmin(@RequestBody Admin admin) {
        System.out.println("hi.........."+admin.getName());
        if (admin.getName() == null || admin.getUsername() == null || admin.getPassword() == null) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body("Invalid request data");
        }
        adminRepository.save(admin);
        // Save admin logic here...
        return ResponseEntity.status(HttpStatus.CREATED).body("Admin registered successfully");
    }

@GetMapping("/read/{id}")
public String getNameOfAdmin(@PathVariable String id) {
    System.out.println("mkomko");
    return adminRepository.findById(id).map(Admin::getName).orElse("Not Found");
}

    
}
