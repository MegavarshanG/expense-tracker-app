import 'package:flutter/material.dart';
import 'package:webifyapp/screens/FPS.dart';
import 'package:webifyapp/screens/home_screen.dart';
import 'package:webifyapp/screens/staffprofile.dart';
import '../services/api_service.dart';

class StaffLogin extends StatefulWidget {
  @override
  _StaffLoginState createState() => _StaffLoginState();
}

class _StaffLoginState extends State<StaffLogin> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade900, Colors.purple.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              margin: EdgeInsets.symmetric(horizontal: 25),
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock, size: 70, color: Colors.purple.shade900),
                      SizedBox(height: 10),
                      Text(
                        "Staff Login",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple.shade900,
                        ),
                      ),
                      SizedBox(height: 20),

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

                      SizedBox(height: 20),

                      // Login Button
                      ElevatedButton(
  onPressed: () async {
    if (_formKey.currentState!.validate()) {
      bool success = await ApiService.staffLogin(
        usernameController.text,
        passwordController.text,
      );
      
      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => StaffProfileScreen(staffId: usernameController.text,)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid Credentials')),
        );
      }
    }
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.purple.shade900,
    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  ),
  child: Text(
    "Login",
    style: TextStyle(fontSize: 18, color: Colors.white),
  ),
),

                      SizedBox(height: 10),

                      // Forgot Password Button
                      TextButton(
                        onPressed: () {
                          Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ForgetPasswordScreen()),
    );
                        },
                        child: Text(
                          "Forgot Password?",
                          style: TextStyle(color: Colors.purple.shade900),
                        ),
                      ),

                      // Back to Home
                      TextButton(
                        onPressed: () {
                          Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
    );
                        },
                        child: Text(
                          "Back to Home",
                          style: TextStyle(color: Colors.purple.shade900),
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
          prefixIcon: Icon(icon, color: Colors.purple.shade900),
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
          prefixIcon: Icon(Icons.lock, color: Colors.purple.shade900),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: Colors.purple.shade900,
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
        validator: (value) => value!.isEmpty ? "$label is required" : null,
      ),
    );
  }
}
