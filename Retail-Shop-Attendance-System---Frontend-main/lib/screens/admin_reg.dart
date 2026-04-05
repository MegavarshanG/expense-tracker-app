import 'package:flutter/material.dart';
import 'package:http/src/response.dart';
import 'package:webifyapp/screens/admin_login.dart';
import 'package:webifyapp/screens/home_screen.dart';
import '../services/api_service.dart'; // Import API service

class AdminRegistration extends StatefulWidget {
  @override
  _AdminRegistrationState createState() => _AdminRegistrationState();
}

class _AdminRegistrationState extends State<AdminRegistration> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  TextEditingController nameController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade900, Colors.blue.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Admin Registration",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900,
                        ),
                      ),
                      SizedBox(height: 20),

                      // Name Field
                      _buildTextField(
                        controller: nameController,
                        label: "Name",
                        icon: Icons.person,
                      ),

                      // Username Field
                      _buildTextField(
                        controller: usernameController,
                        label: "Username",
                        icon: Icons.account_circle,
                      ),

                      // Password Field
                      _buildPasswordField(
                        controller: passwordController,
                        label: "Password",
                      ),

                      // Confirm Password Field
                      _buildPasswordField(
                        controller: confirmPasswordController,
                        label: "Confirm Password",
                      ),

                      SizedBox(height: 20),

                      // Register Button
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            print("Register button clicked!");

                            Future<Response> a = ApiService.registerAdmin(
                              nameController.text,
                              usernameController.text,
                              passwordController.text,
                            );
                            

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(a=="Admin registered successfully"
                                    ? 'Registration Failed'
                                    : 'Registration Successful'),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade900,
                          padding: EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          "Register",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                      SizedBox(height: 10),

                      // Login Button
                      TextButton(
                        onPressed: () {
                          Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AdminLogin()),
    );
                        },
                        child: Text(
                          "Already have an account? Login",
                          style: TextStyle(color: Colors.blue.shade900),
                        ),
                      ),
                      
                      // Back Button to Home
                      TextButton(
                        onPressed: () {
                          Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
    );
                        },
                        child: Text(
                          "Back to Home",
                          style: TextStyle(color: Colors.blue.shade900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Function to build text fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        style: TextStyle(fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue.shade900),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (value) => value!.isEmpty ? "$label is required" : null,
      ),
    );
  }

  // Function to build password fields
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        obscureText: _obscurePassword,
        style: TextStyle(fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(Icons.lock, color: Colors.blue.shade900),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: Colors.blue.shade900,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (value) {
          if (value!.isEmpty) return "$label is required";
          if (label == "Confirm Password" && value != passwordController.text) {
            return "Passwords do not match";
          }
          return null;
        },
      ),
    );
  }
}