package com.example.webifybck.repository;



import com.example.webifybck.model.Admin;
import com.example.webifybck.model.Staff;
import org.springframework.data.mongodb.repository.MongoRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface StaffRepository extends MongoRepository<Staff, String> {

    void save(Admin staff);
}

