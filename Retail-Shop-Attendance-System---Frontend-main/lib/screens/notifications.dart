import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'reseponsescreen.dart';

class NotificationsScreen extends StatefulWidget {
  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }
Future<void> _clearAllNotifications() async {
  final response = await http.delete(Uri.parse("http://192.168.226.85:8080/api/leave/clear-all"));

  if (response.statusCode == 200) {
    setState(() {
      notifications.clear();
    });
  } else {
    print("Error clearing notifications: ${response.statusCode}");
  }
}
Future<void> _deleteNotification(String? id) async {
  print("Attempting to delete notification with ID: $id"); // Debugging line

  if (id == null || id.isEmpty) {
    print("Error: Received empty or null ID for deletion.");
    return;
  }

  final response = await http.delete(Uri.parse("http://192.168.226.85:8080/api/leave/delete/$id"));

  if (response.statusCode == 200) {
    setState(() {
      notifications.removeWhere((notification) => notification['id'] == id);
    });
  } else {
    print("Error deleting notification: ${response.statusCode}");
  }
}





  // Fetch notifications from backend
  Future<void> fetchNotifications() async {
  final response = await http.get(Uri.parse("http://192.168.226.85:8080/api/leave/all"));

  if (response.statusCode == 200) {
    print("API Response: ${response.body}"); // Debugging line
    
    List<dynamic> data = jsonDecode(response.body);
    setState(() {
      notifications = data.map((item) {
        String id = item.containsKey("id") ? item["id"].toString() : "";  // Use "id" instead of "_id"
        print("Fetched Notification ID: $id"); // Debugging line

        return {
          "id": id,  
          "staff": item["staffId"] ?? "Unknown",
          "message": "Leave request from ${item['startDate'] ?? 'N/A'} to ${item['endDate'] ?? 'N/A'} - ${item['reason'] ?? 'No reason provided'}"
        };
      }).toList();
    });
  } else {
    print("Error fetching notifications: ${response.statusCode}");
  }
}




  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Notifications"),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: const Color.fromARGB(255, 0, 0, 0)),
            onPressed: fetchNotifications, // Refresh data
          ),
          IconButton(
            icon: Icon(Icons.delete_sweep, color: const Color.fromARGB(255, 0, 0, 0)),
            onPressed: _clearAllNotifications,
          ),
        ],
      ),
      backgroundColor: Colors.blueGrey[800],
      body: notifications.isEmpty
          ? Center(
              child: Text(
                "No notifications found",
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
            )
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  color: Colors.blueGrey[700],
                  child:  // Import ResponseScreen

ListTile(
  leading: CircleAvatar(
    child: Text(
      notifications[index]['staff'][0].toUpperCase(),
      style: TextStyle(color: Colors.white),
    ),
    backgroundColor: Colors.blueAccent,
  ),
  title: Text(
    notifications[index]['staff'],
    style: TextStyle(color: Colors.white, fontSize: 18),
  ),
  subtitle: Text(
    notifications[index]['message'],
    style: TextStyle(color: Colors.white70),
  ),
  trailing: IconButton(
    icon: Icon(Icons.delete, color: Colors.red),
    onPressed: () => _deleteNotification(notifications[index]['id']),
  ),
  onTap: () {
  String nId = notifications[index]['id']; // Correct key
  print("Navigating to ResponseScreen with staffId: $nId");

  Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ResponseScreen(nId: nId, staffId: notifications[index]['staff']),
  ),
);

},
),

                );
              },
            ),
    );
  }
}
