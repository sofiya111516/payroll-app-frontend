import 'package:flutter/material.dart';
import 'dart:async';
import '../utils/attendance_service.dart';
import '../models/attendance_model.dart';
import '../utils/notification_service.dart';

class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});

  @override
  _DashboardHomeState createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {

  DateTime? loginTime;
  DateTime? logoutTime;

  Duration workingDuration = Duration.zero;
  Timer? timer;

  // 🔥 START DUTY
  void startDuty() {
  loginTime = DateTime.now();
  logoutTime = null;
  workingDuration = Duration.zero;

  timer?.cancel();

  // 🔔 LOGIN NOTIFICATION (yaha hona chahiye)
  NotificationService.add(
    "Logged in",
    formatTime(loginTime),
  );

  timer = Timer.periodic(Duration(seconds: 1), (_) {
    setState(() {
      workingDuration = DateTime.now().difference(loginTime!);
    });
  });

  setState(() {});
}
  // 🔥 END DUTY
void endDuty() {
  if (loginTime == null) return;

  logoutTime = DateTime.now();
  timer?.cancel();

  Duration total = workingDuration;

  double hours = total.inMinutes / 60;

  String ot = hours > 8 ? (hours - 8).toStringAsFixed(1) : "0";

  String salary = hours <= 8
      ? (hours * 100).toStringAsFixed(0)
      : ((8 * 100) + ((hours - 8) * 150)).toStringAsFixed(0);

  // 🔥 SAVE DATA
  AttendanceService.add(
    AttendanceModel(
      date: "${DateTime.now().day}/${DateTime.now().month}",
      login: formatTime(loginTime),
      logout: formatTime(logoutTime),
      hours: formatDuration(total),
      ot: ot,
      salary: salary,
    ),
  );

  // 🔔 LOGOUT NOTIFICATION
  NotificationService.add(
    "Logged out",
    formatTime(logoutTime),
  );

  setState(() {});
}

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String formatTime(DateTime? time) {
    if (time == null) return "-";
    return "${time.hour}:${time.minute.toString().padLeft(2, '0')}";
  }

  String formatDuration(Duration d) {
    return "${d.inHours}h ${d.inMinutes % 60}m";
  }

  String getShift(DateTime? loginTime) {
    if (loginTime == null) return "-";

    int hour = loginTime.hour;

    if (hour >= 6 && hour < 14) return "Morning";
    if (hour >= 14 && hour < 22) return "Evening";
    return "Night";
  }

  Widget buildMiniCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: (MediaQuery.of(context).size.width - 40) / 2,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          SizedBox(height: 5),
          Text(title, style: TextStyle(fontSize: 12)),
          Text(value,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    bool isLoggedOut = logoutTime != null;

    String hours = loginTime == null
        ? "-"
        : formatDuration(workingDuration);

    String ot = isLoggedOut
        ? "${(workingDuration.inHours - 8).clamp(0, 100)}h"
        : "-";

    String salary = isLoggedOut
        ? "₹${workingDuration.inHours * 100}"
        : "-";

    String shift = getShift(loginTime);

    IconData shiftIcon;
    Color shiftColor;

    if (shift == "Morning") {
      shiftIcon = Icons.wb_sunny;
      shiftColor = Colors.orange;
    } else if (shift == "Evening") {
      shiftIcon = Icons.wb_twilight;
      shiftColor = Colors.deepOrange;
    } else {
      shiftIcon = Icons.nightlight_round;
      shiftColor = Colors.indigo;
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // 🔥 PROFILE
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.deepPurple,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Hi, Sofiya 👋",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text("Employee", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // 🔥 WORKING HOURS CARD
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.blue],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Working Hours",
                          style: TextStyle(color: Colors.white70)),
                      SizedBox(height: 5),
                      Text(
                        hours,
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // 🔥 GRID CARDS
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    buildMiniCard("Login",
                        formatTime(loginTime), Icons.login, Colors.green),

                    buildMiniCard("Logout",
                        isLoggedOut ? formatTime(logoutTime) : "-",
                        Icons.logout, Colors.red),

                    buildMiniCard("Shift",
                        shift, shiftIcon, shiftColor),

                    buildMiniCard("OT",
                        ot, Icons.flash_on, Colors.orange),

                    buildMiniCard("Salary",
                        salary, Icons.currency_rupee, Colors.purple),

                    buildMiniCard(
  "Leaves",
  NotificationService.getApprovedLeavesCount().toString(),
  Icons.event,
  Colors.teal,
),
                  ],
                ),

                SizedBox(height: 25),

                // 🔥 COMPACT BUTTONS
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    // START BUTTON
                    ElevatedButton.icon(
                      onPressed: startDuty,
                      icon: Icon(Icons.play_arrow),
                      label: Text("Start"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),

                    SizedBox(width: 15),

                    // END BUTTON
                    ElevatedButton.icon(
                      onPressed: endDuty,
                      icon: Icon(Icons.stop),
                      label: Text("End"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange, // 🔥 red hata diya
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}