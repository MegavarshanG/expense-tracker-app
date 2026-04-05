package com.example.webifybck.model;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

@Document(collection = "admins") // Store data in MongoDB collection
public class Admin {
    @Id
    private String username;
    private String name;
    private String password;

    // Constructor
    public Admin(String name, String username, String password) {
        this.name = name;
        this.username = username;
        this.password = password;
    }



    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
}

