import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'employee_dashboard.dart';
import 'admin_dashboard.dart'; // contains AdminHomePage

class LoginScreen extends StatefulWidget {
  final String role;

  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  TextEditingController idController = TextEditingController();
  TextEditingController passController = TextEditingController();

  // 🔥 FINAL LOGIN FUNCTION
  void login() async {
    String id = idController.text.trim();      // 🔥 FIX
    String pass = passController.text.trim();  // 🔥 FIX

    SharedPreferences prefs = await SharedPreferences.getInstance();

    // ✅ ADMIN LOGIN
    if (widget.role == "admin" &&
        id.toLowerCase() == "admin" &&     // 🔥 extra safe
        pass == "admin123") {

      await prefs.setBool("isLoggedIn", true);
      await prefs.setString("role", "admin");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminHomePage()),
      );
    }

    // ✅ EMPLOYEE LOGIN (same as before)
    else if (widget.role == "employee") {

      await prefs.setBool("isLoggedIn", true);
      await prefs.setString("role", "employee");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => EmployeeDashboard()),
      );
    }

    // ❌ INVALID
    else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid Credentials")),
      );
    }
  }

  void showPopup() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Forgot Password"),
        content: const Text("Contact admin to reset your password"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade400, Colors.blue.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Center(
          child: SingleChildScrollView(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              margin: const EdgeInsets.all(20),

              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.deepPurple,
                        child: Icon(
                          widget.role == "admin"
                              ? Icons.admin_panel_settings
                              : Icons.person,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        "${widget.role.toUpperCase()} LOGIN",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 25),

                      TextField(
                        controller: idController,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.person),
                          labelText: widget.role == "admin"
                              ? "Admin ID"
                              : "Employee ID",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      TextField(
                        controller: passController,
                        obscureText: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock),
                          labelText: "Password",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: login,
                          child: const Text("Login"),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextButton(
                        onPressed: showPopup,
                        child: const Text("Forgot Password?"),
                      )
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
}