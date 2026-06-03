import 'dart:async';

import 'package:flutter/material.dart';
import 'role_selection.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // 🔥 AUTO NAVIGATION
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,

        MaterialPageRoute(builder: (_) => const RoleSelection()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        width: double.infinity,

        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A00E0), Color(0xFF3B82F6), Color(0xFF00C6FB)],

            begin: Alignment.topLeft,

            end: Alignment.bottomRight,
          ),
        ),

        child: Stack(
          children: [
            // 🔥 TOP CIRCLE
            Positioned(
              top: -120,

              left: -100,

              child: Container(
                width: 280,

                height: 280,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),

            // 🔥 BOTTOM CIRCLE
            Positioned(
              bottom: -140,

              right: -120,

              child: Container(
                width: 320,

                height: 320,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),

            // 🔥 MAIN CONTENT
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    // 🔥 HOSPITAL ICON
                    Container(
                      padding: const EdgeInsets.all(24),

                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),

                        shape: BoxShape.circle,

                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),

                          width: 2,
                        ),
                      ),

                      child: const Icon(
                        Icons.local_hospital,

                        size: 80,

                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // 🔥 HOSPITAL NAME
                    Text(
                      "Shri Swami Samarth Hospital",

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: width < 700 ? 28 : 36,

                        fontWeight: FontWeight.bold,

                        color: Colors.white,

                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 🔥 SUBTITLE
                    Text(
                      "Smart Attendance & Staff Management System",

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: width < 700 ? 15 : 18,

                        color: Colors.white.withOpacity(0.85),

                        letterSpacing: 0.5,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // 🔥 LOADING
                    // 🔥 ADD THIS NEW CRAZY LOADING UI
                    SizedBox(
                      height: 90,

                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,

                            children: List.generate(3, (index) {
                              return TweenAnimationBuilder(
                                tween: Tween<double>(begin: 8, end: 22),

                                duration: Duration(
                                  milliseconds: 500 + (index * 200),
                                ),

                                curve: Curves.easeInOut,

                                builder: (context, value, child) {
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 400),

                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),

                                    width: 14,

                                    height: value,

                                    decoration: BoxDecoration(
                                      color: Colors.white,

                                      borderRadius: BorderRadius.circular(20),

                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.4),

                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }),
                          ),

                          const SizedBox(height: 18),

                          Text(
                            "Initializing System...",

                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),

                              fontSize: 16,

                              fontWeight: FontWeight.w500,

                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 🔥 FOOTER
            Positioned(
              bottom: 14,

              right: 16,

              child: Text(
                "© 2025 NATHAY TECHNOLOGIES • +91 7385346634",

                textAlign: TextAlign.right,

                style: TextStyle(
                  color: Colors.white.withOpacity(0.55),

                  fontSize: 11,

                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
