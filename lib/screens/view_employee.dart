import 'package:flutter/material.dart';
import '../employee.dart';
import 'employee_detail.dart';

class ViewEmployeePage extends StatefulWidget {
  const ViewEmployeePage({super.key});

  @override
  State<ViewEmployeePage> createState() => _ViewEmployeePageState();
}

class _ViewEmployeePageState extends State<ViewEmployeePage> {

  List<Employee> employees = [
    Employee(
      name: "Rahul Sharma",
      bank: "SBI",
      accountNo: "1234567890",
      salary: 20000,
      leaves: 2,
      overtimeHours: 10,
    ),
    Employee(
      name: "Amit Verma",
      bank: "HDFC",
      accountNo: "9876543210",
      salary: 18000,
      leaves: 1,
      overtimeHours: 5,
    ),
    Employee(
      name: "Sneha Patil",
      bank: "ICICI",
      accountNo: "4567891230",
      salary: 22000,
      leaves: 3,
      overtimeHours: 8,
    ),
  ];

  @override
  Widget build(BuildContext context) {

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),

      body: Center(
        child: Container(
          width: isMobile ? double.infinity : 1000, // ✅ FIX
          padding: const EdgeInsets.all(20),

          child: isMobile
              ? SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [

                      /// 🔥 SEARCH FIRST
                      rightPanel(),

                      const SizedBox(height: 20),

                      /// 🔥 EMPLOYEE LIST
                      employeeList(),
                    ],
                  ),
                )

              : Row(
                  children: [

                    /// LEFT
                    Expanded(flex: 3, child: employeeList()),

                    const SizedBox(width: 20),

                    /// RIGHT
                    Expanded(child: rightPanel()),
                  ],
                ),
        ),
      ),
    );
  }

  /// 🔷 EMPLOYEE LIST
  Widget employeeList() {
    return Column(
      children: employees.map((emp) {

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EmployeeDetail(emp: emp),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff6a11cb), Color(0xff2575fc)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [

                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(emp.name[0]),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(emp.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      Text(emp.bank,
                          style: const TextStyle(color: Colors.white70)),
                      Text(emp.accountNo,
                          style: const TextStyle(color: Colors.white60)),
                    ],
                  ),
                ),

                const Icon(Icons.arrow_forward_ios, color: Colors.white)
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  /// 🔷 RIGHT PANEL
  Widget rightPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text(
          "Employee Search",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        TextField(
          decoration: InputDecoration(
            hintText: "Search name...",
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          "Employee of the Month",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        buildMiniCard("Rahul Sharma", "Top Performer"),

        const SizedBox(height: 20),

        const Text(
          "Recent Hires",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        buildMiniCard("Amit Verma", "New Joiner"),
        buildMiniCard("Sneha Patil", "New Joiner"),
      ],
    );
  }

  Widget buildMiniCard(String name, String role) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const CircleAvatar(child: Icon(Icons.person)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name),
              Text(role, style: const TextStyle(color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }
}