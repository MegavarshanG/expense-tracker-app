import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class ResponseScreen extends StatefulWidget {
  final String nId;
  final String staffId;

  // Correct constructor
  const ResponseScreen({required this.nId, required this.staffId, Key? key})
      : super(key: key);

  @override
  _ResponseScreenState createState() => _ResponseScreenState();
}

class _ResponseScreenState extends State<ResponseScreen> {
  DateTime selectedDate = DateTime.now();
  String staffName = "Loading...";
  int totalDaysWorked = 0;
  late String counts = "0";
  var attendanceStatus;
  Map<String, dynamic>? leaveRequest;

  void initState() {
    super.initState();
    print(
        "🚀 Navigating to ResponseScreen with nId,staffId: ${widget.nId},${widget.staffId}");
    fetchLeaveRequest();
  }

  Future<void> fetchStaffDetails() async {
    try {
      final responseName = await http.get(
          Uri.parse('http://192.168.226.85:8080/api/staff/${widget.staffId}'));
      final responseWorkDays = await http.get(Uri.parse(
          'http://192.168.226.85:8080/api/attendance/staffworks/${widget.staffId}'));

      print("Response Name Status: ${responseName.statusCode}");
      print("Response Work Days Status: ${responseWorkDays.statusCode}");

      if (responseName.statusCode == 200 &&
          responseWorkDays.statusCode == 200) {
        var nameData = json.decode(responseName.body);
        var workData = json.decode(responseWorkDays.body);

        print("Response Name: $nameData");
        print("Response Work Days: $workData");
        counts = "$workData";
        setState(() {
          staffName =
              nameData.containsKey('name') ? nameData['name'] : "No name found";
          totalDaysWorked =
              workData.containsKey('daysWorked') ? workData['daysWorked'] : 0;
        });
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      setState(() {
        staffName = "Error fetching data";
      });
      print("Error: $e");
    }
  }

  Future<void> fetchLeaveRequest() async {
    try {
      final response = await http
          .get(Uri.parse('http://192.168.226.85:8080/api/leave/${widget.nId}'));

      if (response.statusCode == 200) {
        setState(() {
          leaveRequest = json.decode(response.body);
        });

        // Call fetchStaffDetails only after staffId is updated
        fetchStaffDetails();
      }
    } catch (e) {
      print("Error fetching leave request: $e");
    }
  }

  Future<void> updateLeaveStatus(String status) async {
    print("Update Called");
    try {
     

      final response = await http.post(
        Uri.parse('http://192.168.226.85:8080/api/leave/update'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id': widget.nId, // Ensure the key matches the backend field name
          'status': status,
         
        }),
      );

      if (response.statusCode == 200) {
        print("Leave status updated successfully");
      } else {
        print(
            "Failed to update leave status: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("Error updating leave status: $e");
    }
  }

  void _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2022),
      lastDate: DateTime(2030),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> fetchAttendanceStatus() async {
    try {
      final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

      final response = await http.get(
        Uri.parse(
            'http://192.168.226.85:8080/api/attendance/check?staffId=${widget.staffId}&date=$formattedDate'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          attendanceStatus = data['status']; // "Present" or "Absent"
        });
      } else {
        throw Exception('Failed to fetch attendance status');
      }
    } catch (e) {
      setState(() {
        attendanceStatus = "Error fetching data";
      });
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text("Staff Profile"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 15),
            Text(
              staffName,
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            SizedBox(height: 15),

            // Days Worked Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text("Total Days Worked",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.deepPurple)),
                    SizedBox(height: 5),
                    Text(counts,
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87)),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Select Date Button
            ElevatedButton(
              onPressed: () async {
                _selectDate(context); // Select date
                await fetchAttendanceStatus(); // Fetch attendance status
              },
              child: Text(
                "Select Date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}",
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Attendance Status: $attendanceStatus",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),

            SizedBox(height: 20),

            // Leave Request Card

            leaveRequest != null
                ? Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Leave Request Details",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple)),
                          Divider(),
                          Text("📌 Staff ID: ${widget.staffId}",
                              style: TextStyle(fontSize: 16)),
                          Text(
                              "📅 Start Date: ${leaveRequest!['startDate'] ?? 'N/A'}",
                              style: TextStyle(fontSize: 16)),
                          Text(
                              "📅 End Date: ${leaveRequest!['endDate'] ?? 'N/A'}",
                              style: TextStyle(fontSize: 16)),
                          Text(
                              "🕒 Half Day: ${leaveRequest!['isHalfDay'] == true ? 'Yes' : 'No'}",
                              style: TextStyle(fontSize: 16)),
                          Text(
                              "📝 Reason: ${leaveRequest!['reason'] ?? 'No reason provided'}",
                              style: TextStyle(fontSize: 16)),
                          Text(
                              "🔖 Status: ${leaveRequest!['status'] ?? 'Pending'}",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87)),
                          SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton(
                                onPressed: () => updateLeaveStatus("Approved"),
                                child: Text("Approve"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 10),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => updateLeaveStatus("Rejected"),
                                child: Text("Reject"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 10),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                : CircularProgressIndicator(), // Show loading indicator until data is fetched
          ],
        ),
      ),
    );
  }
}
