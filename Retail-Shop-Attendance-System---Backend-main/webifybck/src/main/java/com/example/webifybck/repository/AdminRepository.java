package com.example.webifybck.repository;

import org.springframework.data.mongodb.repository.MongoRepository;
import com.example.webifybck.model.Admin;

public interface AdminRepository extends MongoRepository<Admin, String> {
    Admin findByUsername(String username); // Find admin by username
}
