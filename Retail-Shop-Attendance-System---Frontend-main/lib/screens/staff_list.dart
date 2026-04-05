import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StaffListScreen extends StatefulWidget {
  @override
  _StaffListScreenState createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  List<Map<String, dynamic>> staffList = [];

  @override
  void initState() {
    super.initState();
    fetchStaff();
  }

  // Fetch staff data from backend
  Future<void> fetchStaff() async {
    try {
      var response = await http.get(Uri.parse("http://192.168.226.85:8080/api/all/staff"));
      if (response.statusCode == 200) {
        setState(() {
          staffList = List<Map<String, dynamic>>.from(json.decode(response.body));
        });
      } else {
        print("Failed to load staff: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching staff: $e");
    }
  }
  

  // Function to delete an employee
  Future<void> deleteEmployee(String id) async {
    try {
      var response = await http.delete(Uri.parse("http://192.168.226.85:8080/api/staff/$id"));
      if (response.statusCode == 200) {
        setState(() {
          staffList.removeWhere((staff) => staff['id'] == id);
        });
      } else {
        print("Failed to delete staff: ${response.statusCode}");
      }
    } catch (e) {
      print("Error deleting staff: $e");
    }
  }

  // Function to show a dialog for adding new staff
  void showAddStaffDialog() {
    TextEditingController nameController = TextEditingController();
    TextEditingController idController = TextEditingController();
    TextEditingController passwordController = TextEditingController();
    TextEditingController contactController = TextEditingController();
    TextEditingController addressController = TextEditingController();
    TextEditingController joinDateController = TextEditingController();
    TextEditingController salaryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add New Staff"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _buildTextField("Staff Name", nameController),
                _buildTextField("Staff ID", idController),
                _buildTextField("Password", passwordController, obscureText: true),
                _buildTextField("Contact", contactController),
                _buildTextField("Address", addressController),
                _buildTextField("Join Date", joinDateController),
                _buildTextField("Salary (per month)", salaryController),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: Text("Add"),
              onPressed: () async {
                await addStaff(
                  nameController.text,
                  idController.text,
                  passwordController.text,
                  contactController.text,
                  addressController.text,
                  joinDateController.text,
                  salaryController.text,
                );
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  // Function to add staff to the database
  Future<void> addStaff(String name, String id, String password, String contact, String address, String joinDate, String salary) async {
    try {
      var response = await http.post(
        Uri.parse("http://192.168.226.85:8080/api/staff"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": id,
          "name": name,
          "password": password,
          "contact": contact,
          "address": address,
          "joinDate": joinDate,
          "salary": salary
        }),
      );

      if (response.statusCode == 201) {
        fetchStaff(); // Refresh the list after adding
      } else {
        print("Failed to add staff: ${response.statusCode}");
      }
    } catch (e) {
      print("Error adding staff: $e");
    }
  }

  // Helper widget for text fields
  Widget _buildTextField(String label, TextEditingController controller, {bool obscureText = false}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Staff List"),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: const Color.fromARGB(255, 0, 0, 0)),
            onPressed: showAddStaffDialog,
          ),
        ],
      ),
      backgroundColor: Colors.blueGrey[800],
      body: staffList.isEmpty
          ? Center(
              child: Text(
                "No records found",
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
            )
          : ListView.builder(
              itemCount: staffList.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  color: Colors.blueGrey[700],
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        staffList[index]['name'][0],
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.blueAccent,
                    ),
                    title: Text(
                      staffList[index]['name'],
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteEmployee(staffList[index]['id']),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
