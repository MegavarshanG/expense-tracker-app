import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:table_calendar/table_calendar.dart';
import 'package:webifyapp/screens/staff_list.dart';
import 'package:webifyapp/screens/notifications.dart';
import 'package:webifyapp/screens/attendance.dart';
import 'package:http/http.dart' as http;

class AdminProfile extends StatefulWidget {
  final String Id;
  AdminProfile({required this.Id});

  @override
  _AdminProfileState createState() => _AdminProfileState();
}

class _AdminProfileState extends State<AdminProfile> {
  
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String adminName = " ";

  

  Future<void> fetchAbsentees(DateTime selectedDate) async {
  final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
  final url = Uri.parse("http://192.168.226.85:8080/api/attendance/absentees?date=$formattedDate");

  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      List<String> absentees = List<String>.from(json.decode(response.body));
      print("Absentees on $formattedDate: $absentees");
      
      // Display absentees in UI (modify as needed)
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Absentees on $formattedDate"),
          content: Text(absentees.isNotEmpty ? absentees.join("\n") : "No absentees found"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text("OK"))
          ],
        ),
      );
    } else {
      print("Failed to fetch absentees");
    }
  } catch (e) {
    print("Error: $e");
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Admin Profile"),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      ),
      backgroundColor: Colors.blueGrey[800],
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 10),
              Text(
                widget.Id,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              SizedBox(height: 5),
              Text(
                "Administrator | Webify System",
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              SizedBox(height: 20),

              // Buttons Section
              _buildButton(context, "Staff / Employees", Icons.people,
                  Colors.green, StaffListScreen()),
              _buildButton(context, "Notifications", Icons.notifications,
                  Colors.orange, NotificationsScreen()),
              _buildButton(context, "Take Attendance", Icons.warning,
                  const Color.fromARGB(255, 6, 1, 161), AttendanceScreen()),
                  

              SizedBox(height: 20),

              // Interactive Calendar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TableCalendar(
                  firstDay: DateTime.utc(2000, 1, 1),
                  lastDay: DateTime.utc(2050, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
  setState(() {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
  });
  fetchAbsentees(selectedDay);  // Call the function to fetch absentees
},

                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                    leftChevronIcon:
                        Icon(Icons.chevron_left, color: Colors.white),
                    rightChevronIcon:
                        Icon(Icons.chevron_right, color: Colors.white),
                  ),
                  calendarStyle: CalendarStyle(
                    selectedDecoration: BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                    defaultTextStyle: TextStyle(color: Colors.white),
                    weekendTextStyle: TextStyle(color: Colors.redAccent),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(color: Colors.white70),
                    weekendStyle: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Take Attendance Button
            ],
          ),
        ),
      ),
    );
  }

  // Reusable Button Widget
  Widget _buildButton(BuildContext context, String text, IconData icon,
      Color color, Widget screen) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => screen));
        },
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 15),
          backgroundColor: color,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          minimumSize: Size(double.infinity, 50),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            SizedBox(width: 10),
            Text(text, style: TextStyle(fontSize: 18, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
