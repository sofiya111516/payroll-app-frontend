import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'role_selection.dart';
import 'dashboard_home.dart';
import 'leave_screen.dart';
import 'report_screen.dart';

// 🔥 Notification Service
import '../utils/notification_service.dart';

class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({super.key});

  @override
  _EmployeeDashboardState createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {

  int currentIndex = 0;

  @override
  void initState() {
    super.initState();

    
  }

  final List<Widget> pages = [
    DashboardHome(),
    LeaveScreen(),
    ReportScreen(),
  ];

 void logout() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // 🔥 CLEAR SESSION
  await prefs.clear();

  // 🔔 Notification
  NotificationService.add(
    "Logged out",
    TimeOfDay.now().format(context),
  );

  // 🔥 GO TO ROLE SELECTION SCREEN
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => RoleSelection(),
    ),
    (route) => false,
  );
}
  // 🔥 POPUP NOTIFICATION UI
  void showNotificationsPopup() {
    showDialog(
      context: context,
      barrierColor: Colors.black26,
      builder: (context) {
        final data = NotificationService.notifications;

        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.only(top: 80, right: 15),
            child: Material(
              borderRadius: BorderRadius.circular(12),
              elevation: 10,
              child: Container(
                width: 300,
                constraints: BoxConstraints(maxHeight: 350),
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),

                child: data.isEmpty
                    ? Center(child: Text("No Notifications"))
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          final n = data[index];

                          return Container(
                            margin: EdgeInsets.only(bottom: 8),
                            padding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: Colors.grey.shade300),
                            ),

                            child: Row(
                              children: [
                                Icon(Icons.notifications,
                                    size: 16,
                                    color: Colors.deepPurple),

                                SizedBox(width: 8),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        n.title,
                                        style: TextStyle(fontSize: 13),
                                      ),
                                      Text(
                                        n.time,
                                        style: TextStyle(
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
    return Scaffold(
      body: pages[currentIndex],

      // 🔴 LOGOUT BUTTON
      floatingActionButton: currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: Colors.red,
              onPressed: logout,
              child: Icon(Icons.logout),
            )
          : null,

      // 🔥 Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,

        onTap: (index) {
          if (index == 3) {
            // 🔔 ALERT CLICK = POPUP
            showNotificationsPopup();
          } else {
            setState(() {
              currentIndex = index;
            });
          }
        },

        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.edit), label: "Leave"),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Reports"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Alerts"),
        ],
      ),
    );
  }
}