import 'package:flutter/material.dart';
import 'login_screen.dart';

class RoleSelection extends StatelessWidget {
  const RoleSelection({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Select Role"),
        backgroundColor: Colors.deepPurple,
      ),

      // 🔥 Gradient Background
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
              constraints: BoxConstraints(maxWidth: 400),
              padding: EdgeInsets.all(20),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  buildCard(context, "Employee", Icons.person, "employee"),
                  SizedBox(height: 12),
                  buildCard(context, "Admin", Icons.admin_panel_settings, "admin"),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔥 CLEAN CARD (NO ARROW)
  Widget buildCard(BuildContext context, String title, IconData icon, String role) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LoginScreen(role: role),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Row(
          children: [

            // 🔥 ICON
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.deepPurple,
              child: Icon(icon, color: Colors.white, size: 20),
            ),

            SizedBox(width: 14),

            // 🔥 TEXT
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),

          ],
        ),
      ),
    );
  }
}