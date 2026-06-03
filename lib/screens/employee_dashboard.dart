import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'role_selection.dart';
import 'dashboard_home.dart';
import 'leave_screen.dart';
import 'report_screen.dart';

class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({super.key});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  int currentIndex = 0;

  late final List<Widget> pages;

  // 🔔 REAL NOTIFICATIONS
  List notifications = [];

  @override
  void initState() {
    super.initState();

    pages = [const DashboardHome(), LeaveScreen(), ReportScreen()];
  }

  // LOGOUT
  void logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setBool("isLoggedIn", false);

    Navigator.pushAndRemoveUntil(
      context,

      MaterialPageRoute(builder: (_) => RoleSelection()),

      (route) => false,
    );
  }

  // LOAD NOTIFICATIONS
  Future<void> loadNotifications() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      int userId = prefs.getInt("user_id") ?? 0;

      final response = await http.get(
        Uri.parse("http://127.0.0.1:5000/notifications/$userId"),
      );

      if (response.statusCode == 200) {
        setState(() {
          notifications = jsonDecode(response.body);
        });
      }
    } catch (e) {
      print(e);
    }
  }

  //POPUP
  void showNotificationsPopup() async {
    await loadNotifications();

    showDialog(
      context: context,

      barrierColor: Colors.black26,

      builder: (context) {
        return Align(
          alignment: Alignment.topRight,

          child: Padding(
            padding: const EdgeInsets.only(top: 80, right: 15),

            child: Material(
              borderRadius: BorderRadius.circular(12),

              elevation: 10,

              child: Container(
                width: 320,

                constraints: const BoxConstraints(maxHeight: 350),

                padding: const EdgeInsets.all(10),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(12),
                ),

                child:
                    notifications.isEmpty
                        ? const Center(child: Text("No Notifications"))
                        : ListView.builder(
                          physics: BouncingScrollPhysics(),

                          shrinkWrap: true,

                          itemCount: notifications.length,

                          itemBuilder: (context, index) {
                            final n = notifications[index];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),

                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),

                                border: Border.all(color: Colors.grey.shade300),
                              ),

                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  // 🔔 ICON
                                  Container(
                                    padding: const EdgeInsets.all(7),

                                    decoration: BoxDecoration(
                                      color: Colors.deepPurple.withOpacity(0.1),

                                      shape: BoxShape.circle,
                                    ),

                                    child: const Icon(
                                      Icons.notifications,

                                      size: 18,

                                      color: Colors.deepPurple,
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  // 📄 TEXT
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Text(
                                          n["message"],

                                          style: const TextStyle(
                                            fontSize: 13,

                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          n["created_at"] == null ||
                                                  n["created_at"] == "None"
                                              ? "Just now"
                                              : n["created_at"],

                                          style: const TextStyle(
                                            fontSize: 11,

                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },

      child: Scaffold(
        body: IndexedStack(index: currentIndex, children: pages),

        // BOTTOM NAV
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,

          selectedItemColor: Colors.deepPurple,

          unselectedItemColor: Colors.grey,

          onTap: (index) {
            // 🔔 ALERTS
            if (index == 3) {
              showNotificationsPopup();
            } else {
              setState(() {
                currentIndex = index;
              });
            }
          },

          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),

            BottomNavigationBarItem(icon: Icon(Icons.edit), label: "Leave"),

            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: "Reports",
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.notifications),
              label: "Alerts",
            ),
          ],
        ),
      ),
    );
  }
}
