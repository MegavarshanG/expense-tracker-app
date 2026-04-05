package com.example.webifybck.repository;

import java.util.List;

import org.springframework.data.mongodb.repository.MongoRepository;

import com.example.webifybck.model.LeaveRequest;



public interface LeaveRequestRepository extends MongoRepository<LeaveRequest, String> {

    List<LeaveRequest> findByStaffId(String id);

}
