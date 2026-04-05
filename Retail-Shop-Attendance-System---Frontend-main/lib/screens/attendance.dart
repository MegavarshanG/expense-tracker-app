import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class AttendanceScreen extends StatefulWidget {
  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  List<Map<String, dynamic>> staffList = [];
  bool isLoading = true;

  // Fetch staff list from backend
  Future<void> fetchStaffList() async {
    try {
      final staffResponse = await http.get(
        Uri.parse("http://192.168.226.85:8080/api/all/staff"),
      );
      final attendanceResponse = await http.get(
        Uri.parse("http://192.168.226.85:8080/api/attendance/all"),
      );
      print(staffResponse.body);
      print(attendanceResponse.body);

      if (staffResponse.statusCode == 200 &&
          attendanceResponse.statusCode == 200) {
        List<dynamic> staffData = jsonDecode(staffResponse.body);
        List<dynamic> attendanceData = jsonDecode(attendanceResponse.body);

        // Convert attendance data into a Map for quick lookup
        Map<String, String> attendanceMap = {
          for (var item in attendanceData) item["staffid"]: item["status"]
        };
        String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
        String currentTime = DateFormat('HH:mm:ss').format(DateTime.now());

        setState(() {
          staffList = staffData.map((staff) {
            print(staffList);
            return {
              "staffid": staff["id"],
              "name": staff["name"],
              "date": currentDate,
              "time": currentTime,
              "latitude": 0,
              "longitude": 0,
              "isAbsent": attendanceMap[staff["id"]] == "Absent" // Check status
            };
          }).toList();
          isLoading = false;
          print("Updated staffList: $staffList");
        });
      } else {
        throw Exception("Failed to fetch staff or attendance data");
      }
    } catch (error) {
      print("Error fetching staff: $error");
      setState(() => isLoading = false);
    }
  }

  // Toggle attendance status
  void _toggleAttendance(int index) {
    setState(() {
      staffList[index]["isAbsent"] = !staffList[index]["isAbsent"];
    });
  }

  // Submit attendance data to MongoDB via backend
  Future<void> _submitAttendance() async {
    String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
    try {
      List<Map<String, dynamic>> attendanceRecords = staffList.map((staff) {
        return {
          "staffid": staff["staffid"],
          "name": staff["name"],
          "date": currentDate,
          "time": currentTime,
          "latitude": 0,
          "longitude": 0,
          "status": staff["isAbsent"] ? "Absent" : "Present"
        };
      }).toList();
      print("Updated attendanceRecords: $attendanceRecords");
      final response = await http.post(
        Uri.parse("http://192.168.226.85:8080/api/attendance/submit"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(attendanceRecords),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Attendance Submitted Successfully!")),
        );
      } else {
        throw Exception("Failed to submit attendance");
      }
    } catch (error) {
      print("Error submitting attendance: $error");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchStaffList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mark Attendance"),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      ),
      backgroundColor: Colors.blueGrey[800],
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: staffList.isEmpty
                      ? Center(
                          child: Text(
                            "No Staff Found",
                            style:
                                TextStyle(fontSize: 18, color: Colors.white70),
                          ),
                        )
                      : ListView.builder(
                          itemCount: staffList.length,
                          itemBuilder: (context, index) {
                            return Card(
                              margin: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              color: Colors.blueGrey[700],
                              child: ListTile(
                                title: Text(
                                  staffList[index]["name"],
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 18),
                                ),
                                trailing: Switch(
                                  value: staffList[index]["isAbsent"],
                                  onChanged: (value) =>
                                      _toggleAttendance(index),
                                  activeColor: Colors.red,
                                  inactiveTrackColor: Colors.green,
                                ),
                                subtitle: Text(
                                  staffList[index]["isAbsent"]
                                      ? "Absent"
                                      : "Present",
                                  style: TextStyle(
                                    color: staffList[index]["isAbsent"]
                                        ? Colors.red
                                        : Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: ElevatedButton(
                    onPressed: _submitAttendance,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding:
                          EdgeInsets.symmetric(vertical: 12, horizontal: 50),
                      textStyle:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    child: Text("Submit Attendance"),
                  ),
                ),
              ],
            ),
    );
  }
}
