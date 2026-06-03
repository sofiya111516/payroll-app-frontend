import 'package:flutter/material.dart';
import 'login_screen.dart';

class RoleSelection extends StatelessWidget {
  const RoleSelection({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF5B21D0), const Color(0xFF2DA9F1)],

            begin: Alignment.topLeft,

            end: Alignment.bottomRight,
          ),
        ),

        child: Stack(
          children: [
            // 🔥 TOP LEFT CIRCLE
            Positioned(
              top: -120,
              left: -120,

              child: Container(
                width: 280,
                height: 280,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),

            // 🔥 BOTTOM RIGHT CIRCLE
            Positioned(
              bottom: -140,
              right: -140,

              child: Container(
                width: 320,
                height: 320,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),

            // 🔥 MAIN CONTENT
            Center(
              child: SingleChildScrollView(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 450),

                  padding: const EdgeInsets.all(24),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      // 🔥 ICON
                      Container(
                        padding: const EdgeInsets.all(24),

                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),

                            width: 2,
                          ),
                        ),

                        child: const Icon(
                          Icons.local_hospital,

                          color: Colors.white,

                          size: 70,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // 🔥 TITLE
                      const Text(
                        "Choose Your Role",

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: Colors.white,

                          fontSize: 34,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "Hospital Staff Management Portal",

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),

                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 45),

                      // 🔥 EMPLOYEE CARD
                      buildCard(context, "Employee", Icons.person, "employee"),

                      const SizedBox(height: 20),

                      // 🔥 ADMIN CARD
                      buildCard(
                        context,

                        "Admin",

                        Icons.admin_panel_settings,

                        "admin",
                      ),

                      const SizedBox(height: 50),

                      // 🔥 FOOTER
                      Text(
                        "© 2025 NATHAY TECHNOLOGIES",

                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),

                          fontSize: 12,

                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 REPLACE ONLY buildCard() FUNCTION
  // BAKI SAB SAME RAKHO

  Widget buildCard(
    BuildContext context,

    String title,

    IconData icon,

    String role,
  ) {
    double width = MediaQuery.of(context).size.width;

    bool mobile = width < 600;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,

          MaterialPageRoute(builder: (_) => LoginScreen(role: role)),
        );
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),

        width: mobile ? 320 : 500,

        padding: EdgeInsets.symmetric(
          vertical: mobile ? 14 : 16,

          horizontal: mobile ? 14 : 18,
        ),

        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.96),

          borderRadius: BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),

              blurRadius: 15,

              offset: const Offset(0, 6),
            ),
          ],
        ),

        child: Row(
          children: [
            // 🔥 SMALL ICON
            Container(
              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                gradient: const LinearGradient(
                  colors: [Color(0xFF6A35D4), Color(0xFF2DA9F1)],
                ),
              ),

              child: Icon(icon, color: Colors.white, size: mobile ? 20 : 24),
            ),

            SizedBox(width: mobile ? 12 : 16),

            // 🔥 TEXT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: TextStyle(
                      fontSize: mobile ? 20 : 24,

                      fontWeight: FontWeight.bold,

                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    title == "Admin"
                        ? "Manage hospital system"
                        : "Attendance & duty access",

                    style: TextStyle(
                      color: Colors.grey.shade600,

                      fontSize: mobile ? 12 : 14,
                    ),
                  ),
                ],
              ),
            ),

            // 🔥 SMALL ARROW
            Icon(
              Icons.arrow_forward_ios_rounded,

              color: Colors.grey.shade500,

              size: mobile ? 15 : 17,
            ),
          ],
        ),
      ),
    );
  }
}
