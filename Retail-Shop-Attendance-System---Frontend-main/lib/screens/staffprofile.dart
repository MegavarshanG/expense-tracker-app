import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:webifyapp/screens/home_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';

class StaffProfileScreen extends StatefulWidget {
  final String staffId;
  StaffProfileScreen({required this.staffId});
  print(staffId) {
    // TODO: implement print
    throw UnimplementedError();
  }

  @override
  _StaffProfileScreenState createState() => _StaffProfileScreenState();
}

class _StaffProfileScreenState extends State<StaffProfileScreen> {
  DateTime selectedDate = DateTime.now();
  String leaveReason = "";
  DateTime? startDate;
  DateTime? endDate;
  bool isHalfDay = false;
  String halfDayType = "Morning";
  String staffName = "Loading...";
  int totalDaysWorked = 0;
  late String counts1 = '';
  late String counts2 = '';
  late String counts3 = '';
  var attendanceStatus;
  @override
  void initState() {
    super.initState();
    fetchStaffDetails();
    fetchNotifications();
  }

  List<dynamic> notifications = [];

  Future<void> fetchNotifications() async {
    print("started to notify" + widget.staffId);
    final response = await http.get(Uri.parse(
        'http://192.168.226.85:8080/api/leave/notifications/staffs/${widget.staffId}'));

    if (response.statusCode == 200) {
      setState(() {
        notifications =
            List<Map<String, dynamic>>.from(json.decode(response.body));
      });
    } else {
      print("Failed to load notifications");
    }
  }

  //
  //
  Future<String> getDeviceIP() async {
    try {
      // Get local IP address
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.address.startsWith('192.') ||
              addr.address.startsWith('10.')) {
            return addr.address; // Return local IP (e.g., 192.168.x.x)
          }
        }
      }

      // Get public IP address
      final response =
          await http.get(Uri.parse('https://api64.ipify.org?format=json'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['ip']; // Return public IP
      }
    } catch (e) {
      print("Error getting IP: $e");
    }
    return "Unknown IP";
  }
//
//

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
        counts1 = "${workData["Total Days"]}";
        counts2 = "${workData["Total Absent Days"]}";
        counts3 = "${workData["Absent Days in Current Month"]}";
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

  //
  //
  //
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

//

  Future<void> requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print("❌ Location permission denied");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print("❌ Location permission permanently denied");
      return;
    }

    print("✅ Location permission granted");
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // ✅ Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error("Location services are disabled.");
    }

    // ✅ Check & Request Location Permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error("Location permission denied.");
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return Future.error("Location permission permanently denied.");
    }

    // ✅ Get Current Location
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

//
  Future<String?> _getAttendanceStatus(BuildContext context) async {
    return await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Mark Attendance"),
          content: Text("Are you Present or Absent?"),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, "Present"),
              child: Text("✅ Present"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, "Absent"),
              child: Text("❌ Absent"),
            ),
          ],
        );
      },
    );
  }

  Future<void> MarkAttendance() async {
    String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
    String deviceIP = await getDeviceIP();
    // ✅ Step 1: Check and Request Location Permission

    //add pop to get present or absent
    String? status = await _getAttendanceStatus(context);
    if (status == null) return;

    Position position = await _getCurrentLocation();

    double lat = position.latitude;
    double lng = position.longitude;

    print("📍 Location: Lat = $lat, Lng = $lng");

    // ✅ Step 3: Send Data to Backend
    final url = Uri.parse(
        "http://192.168.226.85:8080/api/attendance/submit/${widget.staffId}");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "staffid": widget.staffId,
        "name": staffName,
        "date": currentDate,
        "time": currentTime,
        "latitude": lat,
        "longitude": lng,
        "ip_address": deviceIP,
        "status": status,
      }),
    );

    if (response.statusCode == 200) {
      print("✅ Attendance Submitted");
    } else {
      print("❌ Error: ${response.body}");
    }
  }

//
  Future<void> sendLeaveRequest() async {
    try {
      final response = await http.post(
        Uri.parse('http://192.168.226.85:8080/api/leave/request'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "staffid": widget.staffId,
          "startDate": DateFormat('yyyy-MM-dd').format(startDate!),
          "endDate": DateFormat('yyyy-MM-dd').format(endDate!),
          "isHalfDay": isHalfDay,
          "halfDayType": isHalfDay ? halfDayType : null,
          "reason": leaveReason,
        }),
      );

      if (response.statusCode == 200) {
        print("Leave request submitted successfully");
        Navigator.pop(context);
      } else {
        throw Exception('Failed to submit leave request');
      }
    } catch (e) {
      print("Error: $e");
    }
  }

//
//
//
  void _showLeaveRequestDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Request Leave"),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.red),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: InputDecoration(labelText: "Reason for Leave"),
                  onChanged: (value) {
                    leaveReason = value;
                  },
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2022),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              startDate = picked;
                              endDate = picked;
                              isHalfDay = false;
                            });
                          }
                        },
                        child: Text(startDate != null
                            ? DateFormat('yyyy-MM-dd').format(startDate!)
                            : "Start Date"),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: startDate ?? DateTime.now(),
                            firstDate: startDate ?? DateTime(2022),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              endDate = picked;
                              if (startDate != null && startDate != endDate) {
                                isHalfDay = false;
                              }
                            });
                          }
                        },
                        child: Text(endDate != null
                            ? DateFormat('yyyy-MM-dd').format(endDate!)
                            : "End Date"),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                CheckboxListTile(
                  title: Text("Half Day"),
                  value: isHalfDay,
                  onChanged: (startDate != null &&
                          endDate != null &&
                          startDate == endDate)
                      ? (value) {
                          setState(() {
                            isHalfDay = value!;
                          });
                        }
                      : null,
                ),
                if (isHalfDay)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("First Half"),
                      Radio(
                        value: "Morning",
                        groupValue: halfDayType,
                        onChanged: (value) {
                          setState(() {
                            halfDayType = value.toString();
                          });
                        },
                      ),
                      Text("Second Half"),
                      Radio(
                        value: "Afternoon",
                        groupValue: halfDayType,
                        onChanged: (value) {
                          setState(() {
                            halfDayType = value.toString();
                          });
                        },
                      ),
                    ],
                  ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    await sendLeaveRequest();
                  },
                  child: Text("Send Request"),
                ),
                SizedBox(height: 10),
              ],
            ),
          );
        });
      },
    );
  }

// Function to show notifications in a dialog
  void showNotificationsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Notifications"),
          content: Container(
            width: double.maxFinite,
            child: notifications.isEmpty
                ? Text("No notifications available.")
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return ListTile(
                        title: Text("Status: ${notification['status']}"),
                        subtitle: Text("Reason: ${notification['reason']}"),
                        trailing: Icon(
                          notification['status'] == "Approved"
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: notification['status'] == "Approved"
                              ? Colors.green
                              : Colors.red,
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Close"),
            ),
          ],
        );
      },
    );
  }

  void showNotificationDetails(Map<String, dynamic> notification) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(notification['title']),
          content: Text(notification['message']),
          actions: [
            TextButton(
              child: Text("Close"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Staff Profile"), // Ensure only one title is set
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.black),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              showNotificationsDialog();
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(height: 10),
            Text(
              staffName,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Text("Total Days Worked",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(counts3),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Text("Total leaves",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(counts2),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Text("Total leaves in this Month",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(counts2),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                _selectDate(context); // Select date
                await fetchAttendanceStatus(); // Fetch attendance status
              },
              child: Text(
                "Select Date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}",
              ),
            ),
            SizedBox(height: 20),
            Text(
              "Attendance Status: $attendanceStatus",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _showLeaveRequestDialog,
              child: Text("Request Leave"),
            ),
            ElevatedButton(
              onPressed: () async {
                await requestLocationPermission();
                MarkAttendance();
              },
              child: Text("Mark Your Attendance"),
            ),
          ],
        ),
      ),
    );
  }
}
