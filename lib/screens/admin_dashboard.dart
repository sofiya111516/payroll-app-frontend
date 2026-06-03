// SAME IMPORTS (UNCHANGED)
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'leave_page.dart';
import 'add_employee.dart';
import 'view_employee.dart';
import 'report_page.dart';
import 'role_selection.dart';
import 'monthly_payroll_page.dart';
import 'shift_management_page.dart';
import 'shift_report_page.dart';
import 'absente_calender_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';

// MAIN PAGE

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int selectedIndex = 0;
  final List<Widget> pages = [
    const DashboardContent(),

    LeavePage(),

    AddEmployeePage(),

    ViewEmployeePage(),

    const ReportPage(),

    MonthlyPayrollPage(),

    ShiftManagementPage(),

    ShiftReportPage(),

    AbsenteeCalendarPage(),
  ];
  final List<Map<String, dynamic>> menuItems = [
    {"icon": Icons.dashboard, "title": "Dashboard"},

    {"icon": Icons.note_alt, "title": "Leave"},

    {"icon": Icons.person_add_alt_1, "title": "Add Employee"},

    {"icon": Icons.groups, "title": "Employees"},

    {"icon": Icons.bar_chart, "title": "Reports"},

    {"icon": Icons.currency_rupee, "title": "Monthly Payroll"},

    {"icon": Icons.calendar_month, "title": "Shift Management"},

    {"icon": Icons.summarize, "title": "Shift Report"},

    {"icon": Icons.event_busy, "title": "Absentee Calendar"},
  ];

  void logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => RoleSelection()),
    );
  }

  /// SIDEBAR ITEM

  Widget sideBarItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    bool selected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.deepPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? Colors.white : Colors.black87),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),

      floatingActionButton:
          isMobile
              ? FloatingActionButton(
                backgroundColor: Colors.red,
                onPressed: logout,
                child: const Icon(Icons.logout),
              )
              : null,

      /// MOBILE BOTTOM NAVIGATION
      bottomNavigationBar:
          isMobile
              ? Container(
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(menuItems.length, (index) {
                      bool selected = selectedIndex == index;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: Container(
                          width: 90,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                menuItems[index]["icon"],
                                color:
                                    selected ? Colors.deepPurple : Colors.grey,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                menuItems[index]["title"],
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color:
                                      selected
                                          ? Colors.deepPurple
                                          : Colors.grey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              )
              : null,

      /// BODY
      body: SafeArea(
        child:
            isMobile
                ? pages[selectedIndex]
                : Row(
                  children: [
                    /// DESKTOP SIDEBAR
                    Container(
                      width: 240,
                      color: Colors.white,
                      child: Column(
                        children: [
                          const SizedBox(height: 20),

                          const Text(
                            "Admin Panel",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),

                          const SizedBox(height: 20),

                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: List.generate(menuItems.length, (
                                  index,
                                ) {
                                  return sideBarItem(
                                    icon: menuItems[index]["icon"],
                                    title: menuItems[index]["title"],
                                    index: index,
                                  );
                                }),
                              ),
                            ),
                          ),

                          /// LOGOUT BUTTON
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: GestureDetector(
                              onTap: logout,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.logout, color: Colors.white),
                                    SizedBox(width: 10),
                                    Text(
                                      "Logout",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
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

                    /// PAGE CONTENT
                    Expanded(child: pages[selectedIndex]),
                  ],
                ),
      ),
    );
  }
}

// DASHBOARD

class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  Timer? dashboardTimer;

  bool isYearly = false;

  int totalAttendance = 0;

  int absentToday = 0;

  int leaveApplied = 0;

  int onLeave = 0;

  List<dynamic> todayAbsent = [];

  List<dynamic> todayPresent = [];

  List<dynamic> todayLeaves = [];

  List<dynamic> liveLogs = [];

  List<dynamic> expenseChartData = [];

  Map<String, dynamic> attendanceChartData = {};

  double monthlyExpense = 0;

  Future<void> loadDashboard() async {
    try {
      final response = await http.get(
        Uri.parse("http://127.0.0.1:5000/admin_dashboard"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          totalAttendance = data["total_attendance"] ?? 0;

          absentToday = data["absent_today"] ?? 0;

          leaveApplied = data["leave_applied"] ?? 0;

          onLeave = data["on_leave"] ?? 0;

          todayAbsent = data["today_absent"] ?? [];

          todayPresent = data["today_present"] ?? [];

          todayLeaves = data["today_leaves"] ?? [];

          liveLogs = data["live_logs"] ?? [];

          expenseChartData = data["expense_chart"] ?? [];

          attendanceChartData = data["attendance_chart"] ?? {};

          monthlyExpense = (data["monthly_expense"] ?? 0).toDouble();
        });
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();

    loadDashboard();

    dashboardTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      loadDashboard();
    });
  }

  @override
  void dispose() {
    dashboardTimer?.cancel();

    super.dispose();
  }

  /// POPUP

  void showPopup(String title, List<dynamic> data) {
    showDialog(
      context: context,
      builder:
          (_) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: 380,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff667eea), Color(0xff764ba2)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  ...data.map(
                    (e) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.deepPurple,
                            child: Text(e["name"][0]),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e["name"],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "${e["dept"]} | ${e["desg"]} | ${e["shift"]}",
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  /// CARD WITH HOVER

  Widget card(String n, String t, Color c1, Color c2, VoidCallback onTap) {
    bool hover = false; // ✅ यहाँ define करो

    return SizedBox(
      width: MediaQuery.of(context).size.width < 600 ? double.infinity : 230,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: StatefulBuilder(
          builder: (context, setState) {
            return MouseRegion(
              onEnter: (_) => setState(() => hover = true),
              onExit: (_) => setState(() => hover = false),
              child: GestureDetector(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(12),
                  curve: Curves.easeInOut,

                  transform: Matrix4.identity()..scale(hover ? 1.03 : 1.0),

                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: hover ? [c2, c1] : [c1, c2],
                    ),
                    borderRadius: BorderRadius.circular(12),

                    // 🔥 YE ADD KARNA HAI
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: hover ? 15 : 5,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(t, style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// EXPENSE CHART

  Widget expenseChart() {
    final data = expenseChartData;
    if (data.isEmpty) {
      return Container(
        height: 320,
        alignment: Alignment.center,

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),

        child: const Text("No expense data available"),
      );
    }

    return Container(
      height: 320,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Hospital Expense",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  toggle("Monthly", !isYearly),
                  toggle("Yearly", isYearly),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: BarChart(
              BarChartData(
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,

                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();

                        if (index >= data.length) {
                          return const SizedBox();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),

                          child: Text(
                            data[index]["department"] ?? "",

                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(data.length, (i) {
                  return BarChartGroupData(
                    x: i,

                    barRods: [
                      BarChartRodData(
                        toY: (data[i]["amount"] ?? 0).toDouble(),

                        width: 18,

                        color: Colors.primaries[i % Colors.primaries.length],
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ATTENDANCE CHART (UNCHANGED)

  Widget attendanceChart() {
    if (attendanceChartData.isEmpty) {
      return Container(
        height: 320,
        alignment: Alignment.center,

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),

        child: const Text("No attendance data"),
      );
    }
    return Container(
      height: 320,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Attendance",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,

            child: PieChart(
              PieChartData(
                centerSpaceRadius: 60,
                sections: [
                  PieChartSectionData(
                    value: (attendanceChartData["present"] ?? 0).toDouble(),

                    color: Colors.green,

                    title: "${attendanceChartData["present"] ?? 0}",
                  ),

                  PieChartSectionData(
                    value: (attendanceChartData["late"] ?? 0).toDouble(),

                    color: Colors.orange,

                    title: "${attendanceChartData["late"] ?? 0}",
                  ),

                  PieChartSectionData(
                    value: (attendanceChartData["absent"] ?? 0).toDouble(),

                    color: Colors.red,

                    title: "${attendanceChartData["absent"] ?? 0}",
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,

            children: [
              Text("Present ${attendanceChartData["present"] ?? 0}"),

              Text("Late ${attendanceChartData["late"] ?? 0}"),

              Text("Absent ${attendanceChartData["absent"] ?? 0}"),
            ],
          ),
        ],
      ),
    );
  }

  /// TOTAL EXPENSE BOX

  Widget totalExpenseCard() {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff6a11cb), Color(0xff2575fc)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Total Monthly Expense",
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 10),
          Text(
            "₹ ${monthlyExpense.toStringAsFixed(0)}",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget liveLogsUI() {
    bool isMobile = MediaQuery.of(context).size.width < 700;

    /// EMPTY STATE

    if (liveLogs.isEmpty) {
      return Container(
        height: isMobile ? 140 : 180,

        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff00c6ff), Color(0xff0072ff)],
          ),

          borderRadius: BorderRadius.circular(20),
        ),

        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(
                Icons.access_time_filled,

                color: Colors.white70,

                size: isMobile ? 35 : 45,
              ),

              const SizedBox(height: 10),

              Text(
                "No Live Activity",

                style: TextStyle(
                  color: Colors.white,

                  fontSize: isMobile ? 15 : 18,

                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                "Login / Logout records will appear here",

                textAlign: TextAlign.center,

                style: TextStyle(
                  color: Colors.white70,

                  fontSize: isMobile ? 11 : 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    /// DATA AVAILABLE

    return Container(
      height: isMobile ? 220 : 180,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff00c6ff), Color(0xff0072ff)],
        ),

        borderRadius: BorderRadius.circular(20),
      ),

      child: SingleChildScrollView(
        child: Column(
          children:
              liveLogs.map((e) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),

                  padding: const EdgeInsets.all(10),

                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),

                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,

                        backgroundColor: Colors.white,

                        child: Text(
                          e["name"][0],

                          style: const TextStyle(
                            color: Colors.blue,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              e["name"],

                              overflow: TextOverflow.ellipsis,

                              style: const TextStyle(
                                color: Colors.white,

                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(
                              "${e["dept"]} | ${e["desg"]}",

                              overflow: TextOverflow.ellipsis,

                              style: const TextStyle(
                                color: Colors.white70,

                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,

                        children: [
                          Text(
                            e["time"],

                            style: const TextStyle(color: Colors.white),
                          ),

                          Text(
                            e["type"] == "login"
                                ? "IN"
                                : e["type"] == "late"
                                ? "IN"
                                : "OUT",

                            style: TextStyle(
                              color:
                                  e["type"] == "late"
                                      ? Colors.orangeAccent
                                      : e["type"] == "login"
                                      ? Colors.greenAccent
                                      : Colors.redAccent,

                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////
  /// TODAY ABSENT BOX
  ////////////////////////////////////////////////////
  Widget todayAbsentBox() {
    return Container(
      height: 170,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffff512f), Color(0xffdd2476)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today Absent",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: ListView(
              children:
                  todayAbsent.map((e) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e["name"] ?? "",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(
                            width: 180,

                            child: Text(
                              "${e["dept"]} | ${e["desg"]} | ${e["shift"]}",

                              maxLines: 2,

                              overflow: TextOverflow.ellipsis,

                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          Text(
                            "T.L: ${e["reason"] == "Uninformed" ? "Uninformed" : "Informed"}",
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////
  /// TODAY LEAVE APPLICATION BOX
  ////////////////////////////////////////////////////
  Widget todayLeaveBox() {
    return Container(
      height: 170,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff11998e), Color(0xff38ef7d)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's Leave Applications",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: ListView(
              children:
                  todayLeaves.map((e) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => LeavePage()),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e["name"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              "${e["dept"]} | ${e["desg"]}",
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget toggle(String text, bool active) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isYearly = text == "Yearly";
        });
      },
      child: Container(
        margin: const EdgeInsets.only(left: 5),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.deepPurple : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(color: active ? Colors.white : Colors.black),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final bool isMobile = width < 700;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 20),

      child: SingleChildScrollView(
        child: Column(
          children: [
            /// TOP CARDS
            GridView.count(
              crossAxisCount: isMobile ? 2 : 4,

              shrinkWrap: true,

              physics: const NeverScrollableScrollPhysics(),

              crossAxisSpacing: isMobile ? 10 : 20,

              mainAxisSpacing: isMobile ? 10 : 20,

              childAspectRatio: isMobile ? 1.6 : 1.8,

              children: [
                card(
                  "$totalAttendance",
                  "Total Attendance",
                  Colors.green,
                  Colors.greenAccent,
                  () => showPopup("Total Attendance", todayPresent),
                ),

                card(
                  "$absentToday",
                  "Absent Today",
                  Colors.orange,
                  Colors.deepOrange,
                  () => showPopup("Absent Today", todayAbsent),
                ),

                card(
                  "$leaveApplied",
                  "Leave Applied",
                  Colors.blue,
                  Colors.lightBlue,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => LeavePage()),
                    );
                  },
                ),

                card(
                  "$onLeave",
                  "On Leave",
                  Colors.purple,
                  Colors.purpleAccent,
                  () => showPopup("On Leave", todayLeaves),
                ),
              ],
            ),

            SizedBox(height: isMobile ? 12 : 20),

            /// EXPENSE + LIVE LOGS
            isMobile
                ? Column(
                  children: [
                    totalExpenseCard(),

                    const SizedBox(height: 12),

                    liveLogsUI(),
                  ],
                )
                : Row(
                  children: [
                    Expanded(child: totalExpenseCard()),

                    const SizedBox(width: 15),

                    Expanded(child: liveLogsUI()),
                  ],
                ),

            SizedBox(height: isMobile ? 12 : 20),

            /// CHARTS
            isMobile
                ? Column(
                  children: [
                    expenseChart(),

                    const SizedBox(height: 12),

                    attendanceChart(),
                  ],
                )
                : Row(
                  children: [
                    Expanded(child: expenseChart()),

                    const SizedBox(width: 15),

                    Expanded(child: attendanceChart()),
                  ],
                ),

            SizedBox(height: isMobile ? 12 : 20),

            /// ABSENT + LEAVE
            isMobile
                ? Column(
                  children: [
                    todayAbsentBox(),

                    const SizedBox(height: 12),

                    todayLeaveBox(),
                  ],
                )
                : Row(
                  children: [
                    Expanded(child: todayAbsentBox()),

                    const SizedBox(width: 15),

                    Expanded(child: todayLeaveBox()),
                  ],
                ),

            SizedBox(height: isMobile ? 80 : 20),
          ],
        ),
      ),
    );
  }
}
