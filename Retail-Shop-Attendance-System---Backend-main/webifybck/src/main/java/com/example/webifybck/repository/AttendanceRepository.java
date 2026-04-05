package com.example.webifybck.repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import org.springframework.data.mongodb.repository.MongoRepository;
import org.springframework.stereotype.Repository;

import com.example.webifybck.model.AttendanceModel;

@Repository
public interface AttendanceRepository extends MongoRepository<AttendanceModel, String> {
  
    List<AttendanceModel> findByDate(LocalDate date);
    Optional<AttendanceModel> findByIdAndDate(String staffId, LocalDate date);
    Optional<AttendanceModel> findByStaffidAndDate(String staffid, LocalDate date);
    boolean existsByStaffidAndDate(String staffid, LocalDate date);
    Optional<AttendanceModel> findByStaffid(String staffid);
    List<AttendanceModel> findAllByStaffid(String id);

}

