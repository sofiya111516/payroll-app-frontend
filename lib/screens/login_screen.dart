import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'employee_dashboard.dart';
import 'admin_dashboard.dart';
import 'role_selection.dart'; // ✅ ADD THIS

class LoginScreen extends StatefulWidget {
  final String role;

  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController idController = TextEditingController();
  TextEditingController passController = TextEditingController();
  final String baseUrl = "http://127.0.0.1:5000";

  // 🔥 LOGIN FUNCTION
  void login() async {
    String id = idController.text.trim();
    String pass = passController.text.trim();

    if (id.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),

        headers: {"Content-Type": "application/json"},

        body: jsonEncode({"employee_id": id, "password": pass}),
      );

      print(response.body);
      print(response.statusCode);

      // 👇 iske niche already hai
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        SharedPreferences prefs = await SharedPreferences.getInstance();

        print(data);

        await prefs.setInt("user_id", data["id"] ?? 0);

        await prefs.setString("employee_name", data["name"] ?? "");

        await prefs.setString("employee_photo", data["photo"] ?? "");

        await prefs.setBool("isLoggedIn", true);

        await prefs.setString("role", data["role"]);

        print(prefs.getInt("user_id"));

        print(prefs.getString("employee_name"));

        print(prefs.getString("employee_photo"));

        // ✅ ADMIN LOGIN
        if (data["role"] == "admin") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => AdminHomePage()),
          );
        }
        // ✅ EMPLOYEE LOGIN
        else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => EmployeeDashboard()),
          );
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(data["message"])));
      }
    } catch (e) {
      print(e);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // 🔐 FORGOT PASSWORD POPUP
  void showPopup() {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Forgot Password"),
            content: const Text("Contact admin to reset your password"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RoleSelection()),
        );
        return false;
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple.shade400, Colors.blue.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),

          child: Stack(
            children: [
              // 🔙 BACK BUTTON
              Positioned(
                top: 40,
                left: 10,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const RoleSelection()),
                    );
                  },
                ),
              ),

              Center(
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
                                labelText:
                                    widget.role == "admin"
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
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
