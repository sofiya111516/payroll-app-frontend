import 'package:flutter/material.dart';
import 'leave_page.dart';
import 'add_employee.dart';
import 'view_employee.dart';
import 'report_page.dart';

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
  ];

  /// ✅ SAFE LOGOUT (NO ERROR)
  void logout() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),

      /// ✅ LOGOUT BUTTON ADDED HERE
      appBar: AppBar(
        title: const Text("Admin Panel"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          )
        ],
      ),

      /// 🔥 MOBILE NAV BAR (UNCHANGED)
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              currentIndex: selectedIndex,
              onTap: (i) => setState(() => selectedIndex = i),
              selectedItemColor: Colors.deepPurple,
              unselectedItemColor: Colors.grey,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
                BottomNavigationBarItem(icon: Icon(Icons.note), label: ""),
                BottomNavigationBarItem(icon: Icon(Icons.person_add), label: ""),
                BottomNavigationBarItem(icon: Icon(Icons.people), label: ""),
                BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: ""),
              ],
            )
          : null,

      body: SafeArea(
        child: isMobile
            ? pages[selectedIndex]
            : Row(
                children: [

                  /// 🔷 DESKTOP SIDEBAR (UNCHANGED)
                  Container(
                    width: 70,
                    color: Colors.white,
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        IconButton(
                          icon: const Icon(Icons.home),
                          onPressed: () => setState(() => selectedIndex = 0),
                        ),
                        IconButton(
                          icon: const Icon(Icons.note),
                          onPressed: () => setState(() => selectedIndex = 1),
                        ),
                        IconButton(
                          icon: const Icon(Icons.person_add),
                          onPressed: () => setState(() => selectedIndex = 2),
                        ),
                        IconButton(
                          icon: const Icon(Icons.people),
                          onPressed: () => setState(() => selectedIndex = 3),
                        ),
                        IconButton(
                          icon: const Icon(Icons.bar_chart),
                          onPressed: () => setState(() => selectedIndex = 4),
                        ),
                      ],
                    ),
                  ),

                  Expanded(child: pages[selectedIndex]),
                ],
              ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////
// 🔥 DASHBOARD CONTENT (UNCHANGED)
//////////////////////////////////////////////////////////

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Padding(
      padding: const EdgeInsets.all(20),

      child: isMobile
          ? SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text("Good Morning",
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Text("Admin", style: TextStyle(color: Colors.grey)),

                  const SizedBox(height: 10),

                  buildSearch(true),

                  const SizedBox(height: 20),

                  buildCardFull("127", "Total Attendance",
                      Colors.green, Colors.greenAccent),
                  buildCardFull("07", "Absent Today",
                      Colors.orange, Colors.deepOrangeAccent),
                  buildCardFull("04", "Leave Applied",
                      Colors.blue, Colors.lightBlueAccent),
                  buildCardFull("03", "On Leave",
                      Colors.purple, Colors.purpleAccent),

                  const SizedBox(height: 20),

                  chartBox("📊 Monthly Chart"),
                  const SizedBox(height: 10),
                  chartBox("📈 Overview Chart"),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Absent Employees",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        Text("Table will come here"),
                      ],
                    ),
                  ),
                ],
              ),
            )

          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Good Morning",
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        Text("Admin",
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                    buildSearch(false),
                  ],
                ),

                const SizedBox(height: 30),

                Row(
                  children: [
                    buildCard("127", "Total Attendance",
                        Colors.green, Colors.greenAccent),
                    buildCard("07", "Absent Today",
                        Colors.orange, Colors.deepOrangeAccent),
                    buildCard("04", "Leave Applied",
                        Colors.blue, Colors.lightBlueAccent),
                    buildCard("03", "On Leave",
                        Colors.purple, Colors.purpleAccent),
                  ],
                ),

                const SizedBox(height: 30),

                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: chartBox("📊 Monthly Chart")),
                      const SizedBox(width: 20),
                      Expanded(child: chartBox("📈 Overview Chart")),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Absent Employees",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        Text("Table will come here"),
                      ],
                    ),
                  ),
                )
              ],
            ),
    );
  }

  Widget buildSearch(bool isMobile) {
    return SizedBox(
      width: isMobile ? double.infinity : 250,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: const TextField(
          decoration: InputDecoration(
            hintText: "Search...",
            border: InputBorder.none,
            icon: Icon(Icons.search),
          ),
        ),
      ),
    );
  }

  Widget buildCard(String number, String title, Color c1, Color c2) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [c1, c2]),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(number,
                style: const TextStyle(
                    fontSize: 26,
                    color: Colors.white,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget buildCardFull(String number, String title, Color c1, Color c2) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c1, c2]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Text(number,
              style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold)),
          const SizedBox(width: 15),
          Expanded(
            child: Text(title,
                style: const TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  Widget chartBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(child: Text(text)),
    );
  }
}