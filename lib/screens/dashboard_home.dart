import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/notification_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../screens/login_screen.dart';

class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});

  @override
  _DashboardHomeState createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome>
    with AutomaticKeepAliveClientMixin {
  DateTime? loginTime;
  DateTime? logoutTime;

  Duration workingDuration = Duration.zero;

  Timer? timer;

  final String baseUrl = "http://127.0.0.1:5000";

  String employeeName = "Employee";

  String employeePhoto = "";

  // 🔥 DUTY NAME
  String dutyTime = "";

  double totalHours = 0;

  double otHours = 0;

  double salaryAmount = 0;

  double shortHours = 0;

  int leaves = 0;

  int userId = 0;

  bool dutyStarted = false;

  DateTime? activeLoginTime;

  double liveSalary = 0;

  double perHourSalary = 0;

  double requiredHours = 8;

  double liveOt = 0;

  String logoutDisplay = "-";

  //  LOAD DASHBOARD
  Future<void> loadDashboard() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // ✅ LOAD SAVED DATA
      String savedName = prefs.getString("employee_name") ?? "Employee";

      String savedPhoto = prefs.getString("employee_photo") ?? "";

      int savedUserId = prefs.getInt("user_id") ?? 0;

      // ✅ SHOW SAVED DATA FIRST
      setState(() {
        employeeName = savedName;

        employeePhoto =
            savedPhoto.isNotEmpty ? "$baseUrl/uploads/$savedPhoto" : "";

        userId = savedUserId;
      });

      final now = DateTime.now();

      final response = await http.get(
        Uri.parse("$baseUrl/dashboard/$savedUserId/${now.month}/${now.year}"),
      );

      if (response.statusCode != 200) {
        return;
      }

      final data = jsonDecode(response.body);

      print(data);

      setState(() {
        // ✅ NAME
        if (data["name"] != null && data["name"].toString().isNotEmpty) {
          employeeName = data["name"];
        }

        // ✅ PHOTO
        if (data["photo"] != null && data["photo"].toString().isNotEmpty) {
          employeePhoto =
              "$baseUrl/uploads/${data["photo"]}"
              "?t=${DateTime.now().millisecondsSinceEpoch}";
        }

        // ✅ DASHBOARD DATA
        dutyTime = data["duty_time"] ?? "-";

        totalHours = (data["total_hours"] ?? 0).toDouble();

        otHours = (data["ot_hours"] ?? 0).toDouble();

        salaryAmount = (data["salary"] ?? 0).toDouble();

        shortHours = (data["short_hours"] ?? 0).toDouble();

        perHourSalary = (data["per_hour_salary"] ?? 0).toDouble();

        requiredHours = (data["required_hours"] ?? 8).toDouble();

        liveSalary = salaryAmount;

        leaves = int.tryParse(data["leaves"].toString()) ?? 0;

        // ✅ ACTIVE DUTY
        dutyStarted = data["is_active"] ?? false;

        // ✅ TIMER RESTORE
        if (data["is_active"] == true &&
            data["login_time"] != null &&
            data["login_time"].toString().isNotEmpty) {
          activeLoginTime = DateTime.parse(data["login_time"]);

          dutyStarted = true;

          startTimer();
        }
      });
    } catch (e) {
      print(e);
    }
  }

  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (activeLoginTime != null) {
        final duration = DateTime.now().difference(activeLoginTime!);

        final workedHours = duration.inSeconds / 3600;

        int completedHours = workedHours.floor();

        double salary = completedHours * perHourSalary;

        double ot = 0;

        // ✅ OT LOGIC
        if (workedHours > requiredHours) {
          int extraMinutes = ((workedHours - requiredHours) * 60).toInt();

          // 🔥 BELOW 1 HOUR = IGNORE
          if (extraMinutes >= 60) {
            ot = (extraMinutes ~/ 60).toDouble();

            int remainingMinutes = extraMinutes % 60;

            // 🔥 50+ MIN = NEXT HOUR
            if (remainingMinutes >= 50) {
              ot += 1;
            }
          }
        }

        // 🔥 UI UPDATE
        setState(() {
          workingDuration = duration;

          liveSalary = salaryAmount + salary;

          liveOt = ot;
        });
      }
    });
  }

  // START DUTY
  Future<void> startDuty() async {
    final response = await http.post(Uri.parse("$baseUrl/start/$userId"));

    print("STATUS = ${response.statusCode}");
    print("BODY = ${response.body}");

    if (response.statusCode == 200) {
      activeLoginTime = DateTime.now();

      dutyStarted = true;

      workingDuration = Duration.zero;

      NotificationService.add("Logged in", formatTime(activeLoginTime));

      startTimer();

      await loadDashboard();

      setState(() {});
    }
  }

  //  END DUTY
  Future<void> endDuty() async {
    final response = await http.post(Uri.parse("$baseUrl/end/$userId"));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      logoutTime = DateTime.now();

      logoutDisplay = formatTime(logoutTime);

      timer?.cancel();

      dutyStarted = false;

      NotificationService.add("Logged out", formatTime(logoutTime));

      await loadDashboard();

      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await loadDashboard();
    });
  }

  @override
  bool get wantKeepAlive => true;

  // FORMAT TIME
  String formatTime(DateTime? time) {
    if (time == null) return "-";

    return "${time.hour}:"
        "${time.minute.toString().padLeft(2, '0')}";
  }

  // MINI CARD
  Widget buildMiniCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: (MediaQuery.of(context).size.width - 40) / 2,

      height: 120,

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(15),

        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(icon, color: color, size: 22),

          const SizedBox(height: 5),

          Text(title, style: const TextStyle(fontSize: 12)),

          FittedBox(
            fit: BoxFit.scaleDown,

            child: Text(
              value,

              textAlign: TextAlign.center,

              maxLines: 2,

              overflow: TextOverflow.ellipsis,

              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // 🔥 LIVE TIMER
    String hours =
        "${workingDuration.inHours.toString().padLeft(2, '0')}:"
        "${(workingDuration.inMinutes % 60).toString().padLeft(2, '0')}:"
        "${(workingDuration.inSeconds % 60).toString().padLeft(2, '0')}";

    String ot = liveOt > 0 ? "${liveOt.toInt()}h" : "-";

    String salary = "₹${liveSalary.toStringAsFixed(0)}";

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(15),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                //  PROFILE
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,

                      backgroundColor: Colors.deepPurple,

                      backgroundImage:
                          employeePhoto.isNotEmpty
                              ? NetworkImage(employeePhoto)
                              : null,

                      child:
                          employeePhoto.isEmpty
                              ? Text(
                                employeeName.isNotEmpty
                                    ? employeeName[0].toUpperCase()
                                    : "E",
                                style: const TextStyle(color: Colors.white),
                              )
                              : null,
                    ),

                    const SizedBox(width: 10),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          "Hi, $employeeName 👋",

                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Text(
                          "Employee",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // WORKING HOURS
                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.deepPurple, Colors.blue],
                    ),

                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        "Working Hours",

                        style: TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        hours,

                        style: const TextStyle(
                          fontSize: 28,

                          color: Colors.white,

                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // GRID
                Wrap(
                  spacing: 10,

                  runSpacing: 10,

                  children: [
                    buildMiniCard(
                      "In",

                      activeLoginTime != null
                          ? formatTime(activeLoginTime)
                          : "-",

                      Icons.login,

                      Colors.green,
                    ),

                    buildMiniCard(
                      "OUT",

                      logoutDisplay,

                      Icons.logout,

                      Colors.red,
                    ),

                    // 🔥 DUTY TIME
                    buildMiniCard(
                      "Duty",

                      dutyTime,

                      Icons.access_time,

                      Colors.deepOrange,
                    ),

                    buildMiniCard("OT", ot, Icons.flash_on, Colors.orange),

                    buildMiniCard(
                      "Salary",

                      salary,

                      Icons.currency_rupee,

                      Colors.purple,
                    ),

                    buildMiniCard(
                      "Leaves",

                      leaves.toString(),

                      Icons.event,

                      Colors.teal,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                //START END
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    //// START
                    ElevatedButton.icon(
                      onPressed:
                          dutyStarted
                              ? null
                              : () async {
                                await startDuty();
                              },

                      icon: const Icon(Icons.play_arrow),

                      label: const Text("Start"),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,

                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,

                          vertical: 12,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),

                    // END
                    // END
                    ElevatedButton.icon(
                      onPressed:
                          !dutyStarted
                              ? null
                              : () async {
                                await endDuty();
                              },

                      icon: const Icon(Icons.stop),

                      label: const Text("End"),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,

                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,

                          vertical: 12,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 80),

                //APP LOGOUT
                Align(
                  alignment: Alignment.bottomRight,

                  child: FloatingActionButton(
                    backgroundColor: Colors.red,

                    child: const Icon(Icons.logout),

                    onPressed: () async {
                      // DUTY CONTINUE RAHEGI

                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();

                      await prefs.setBool("isLoggedIn", false);

                      Navigator.pushReplacement(
                        context,

                        MaterialPageRoute(
                          builder: (_) => LoginScreen(role: "employee"),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
