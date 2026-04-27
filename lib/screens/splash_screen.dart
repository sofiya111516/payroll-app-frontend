import 'package:flutter/material.dart';
import 'role_selection.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple, Colors.blue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Stack(
          children: [

            // 🔥 CENTER CONTENT
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Icon(Icons.account_balance,
                      size: 80, color: Colors.white),

                  SizedBox(height: 20),

                  Text(
                    "Employee Payroll",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Manage Attendance & Salary",
                    style: TextStyle(color: Colors.white70),
                  ),

                  SizedBox(height: 40),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                          horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepPurple,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => RoleSelection()),
                      );
                    },
                    child: Text("Get Started"),
                  ),
                ],
              ),
            ),

            // 🔥 FOOTER (BOTTOM RIGHT CORNER - FAINT)
            Positioned(
              bottom: 10,
              right: 12,
              child: Text(
                "© 2025 NATHAY TECHNOLOGIES • +91 7385346634",
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5), // 👈 faint effect
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}