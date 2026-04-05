import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import '../models/staff_model.dart';


class ApiService {
  //static const String baseUrl = "http://localhost:8080"; // Change for real device

  static Future<http.Response> registerAdmin(
      String name, String username, String password) async {
    print("Sending request to backend...");
    var uri = Uri.parse("http://192.168.226.85:8080/api/admins/register");
    print("Sending....mak");

    Map<String, String> headers = {"Content-Type": "application/json"};
    Map data = {
      "name": name,
      "username": username,
      "password": password,
    };

    var body = json.encode(data);
    print("try mak");
    try {
      var response = await http.post(uri, headers: headers, body: body);
      print("Response: ${response.statusCode} - ${response.body}");
      return response;
    } catch (e) {
      print("Error: $e");
      throw Exception("Failed to connect to backend.");
    }
  }

  static Future<bool> loginAdmin(String username, String password) async {
    print("try mak");
    try {
      var response = await http.post(
        Uri.parse("http://192.168.226.85:8080/api/admins/adminlogin"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "Name": username,
          "Password": password
        }), // Ensure these match backend params
      );

      if (response.statusCode == 200) {
        print("Login Successful");
        return true;
      } else {
        print("Login Failed: ${response.statusCode} - ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error during login: $e");
      return false;
    }
  }

  

  Future<void> addStaff(Staff staff) async {
    final response = await http.post(
      Uri.parse("http://192.168.226.85:8080/api/staff"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(staff.toJson()), // Convert Staff object to JSON
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      print("Staff added successfully");
    } else {
      print("Error adding staff: ${response.body}");
    }
  }

 






  Future<void> deleteStaff(String id) async {
    final response = await http
        .delete(Uri.parse("http://192.168.226.85:8080/api/staff/$id"));

    if (response.statusCode == 200) {
      print("Staff deleted successfully");
    } else {
      print("Error deleting staff");
    }
  }


  Future<void> submitAttendance(List<Map<String, dynamic>> attendanceList) async {
  final response = await http.post(
    Uri.parse("http://192.168.226.85:8080/api/attendance/submit"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode(attendanceList),
  );

  if (response.statusCode == 200) {
    print("Attendance Submitted Successfully!");
  } else {
    print("Failed to submit attendance: ${response.statusCode}");
  }
}


 static Future<bool> staffLogin(String username, String password) async {
    final response = await http.post(
      Uri.parse("http://192.168.226.85:8080/api/stafflogin"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    if (response.statusCode == 200) {
      return true;  // Login success
    } else {
      return false; // Login failed
    }
  }


}
