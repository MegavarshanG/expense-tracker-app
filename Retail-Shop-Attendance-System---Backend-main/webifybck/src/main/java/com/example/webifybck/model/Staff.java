package com.example.webifybck.model;



import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

@Document(collection = "staffs")
public class Staff {
    @Id
    private String id;
    private String name;
    private String password;
    private String contact;
    private String address;
    private String joinDate;
    private double salary;
    /*
     String? id;
  String name;
  String password;
  String contact;
  String address;
  String joinDate;
  double salary;
     */
    // Constructors
    public Staff() {}

    public Staff(String id,String name, String password, String contact, String address, String joinDate, double salary) {
        
        this.id=id;
        this.name = name;
        this.password = password;
        this.contact = contact;
        this.address = address;
        this.joinDate = joinDate;
        this.salary = salary;
    }

    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getJoinDate() { return joinDate; }
    public void setJoinDate(String joinDate) { this.joinDate = joinDate; }

    public double getSalary() { return salary; }
    public void setSalary(double salary) { this.salary = salary; }
}
