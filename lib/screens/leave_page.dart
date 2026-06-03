import 'package:flutter/material.dart';
import 'admin_dashboard.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  final String baseUrl = "http://127.0.0.1:5000";

  /// 🔥 PENDING (employee form se aayega)
  List pendingLeaves = [];

  List approvedLeaves = [];

  List rejectedLeaves = [];
  List allLeaves = [];

  //////////////////////////////////////////////////////
  /// APPROVE / REJECT
  //////////////////////////////////////////////////////
  Future<void> approve(Map leave) async {
    final response = await http.post(
      Uri.parse("$baseUrl/update_leave/${leave["id"]}"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({"status": "approved"}),
    );

    if (response.statusCode == 200) {
      await fetchLeaves();

      setState(() {});
    }
  }

  Future<void> reject(Map leave) async {
    final response = await http.post(
      Uri.parse("$baseUrl/update_leave/${leave["id"]}"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({"status": "rejected"}),
    );

    if (response.statusCode == 200) {
      await fetchLeaves();

      setState(() {});
    }
  }

  Future<void> fetchLeaves() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/leave_requests"));

      print(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        setState(() {
          allLeaves = data;
          pendingLeaves =
              data
                  .where(
                    (e) =>
                        e["status"].toString().trim().toLowerCase() ==
                        "pending",
                  )
                  .toList();

          approvedLeaves =
              data
                  .where(
                    (e) =>
                        e["status"].toString().trim().toLowerCase() ==
                        "approved",
                  )
                  .toList();

          rejectedLeaves =
              data
                  .where(
                    (e) =>
                        e["status"].toString().trim().toLowerCase() ==
                        "rejected",
                  )
                  .toList();

          pendingLeaves.sort((a, b) => (b["id"] ?? 0).compareTo(a["id"] ?? 0));

          approvedLeaves.sort((a, b) => (b["id"] ?? 0).compareTo(a["id"] ?? 0));

          rejectedLeaves.sort((a, b) => (b["id"] ?? 0).compareTo(a["id"] ?? 0));
        });
      }
    } catch (e) {
      print("FETCH ERROR");
      print(e);
    }
  }

  List getUniqueEmployeeLeaves() {
    Map<int, Map> uniqueEmployees = {};

    List all = [...pendingLeaves, ...approvedLeaves, ...rejectedLeaves];

    for (var leave in all) {
      int userId = leave["user_id"];

      if (!uniqueEmployees.containsKey(userId)) {
        uniqueEmployees[userId] = leave;
      } else {
        if ((leave["id"] ?? 0) > (uniqueEmployees[userId]!["id"] ?? 0)) {
          uniqueEmployees[userId] = leave;
        }
      }
    }

    return uniqueEmployees.values.toList();
  }

  //////////////////////////////////////////////////////
  /// DETAIL POPUP (MAIN LOGIC)
  //////////////////////////////////////////////////////
  void showDetails(Map leave) {
    List employeeHistory =
        allLeaves
            .where(
              (e) => e["user_id"] == leave["user_id"] && e["id"] != leave["id"],
            )
            .toList();

    employeeHistory.sort((a, b) => (b["id"] ?? 0).compareTo(a["id"] ?? 0));

    showDialog(
      context: context,

      builder:
          (_) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),

            child: Container(
              width: 700,

              padding: const EdgeInsets.all(20),

              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      leave["name"],
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    infoRow("Leave Type", leave["leave_type"]),

                    infoRow("From", leave["from_date"]),

                    infoRow("To", leave["to_date"]),

                    infoRow("Reason", leave["reason"]),

                    infoRow("Status", leave["status"]),

                    const SizedBox(height: 25),

                    if (leave["status"] == "pending")
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),

                            onPressed: () async {
                              await approve(leave);

                              Navigator.pop(context);
                            },

                            child: const Text(
                              "Approve",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),

                          const SizedBox(width: 20),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),

                            onPressed: () async {
                              await reject(leave);

                              Navigator.pop(context);
                            },

                            child: const Text(
                              "Reject",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),

                    const SizedBox(height: 35),

                    const Text(
                      "Leave History",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,

                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text("Type")),

                          DataColumn(label: Text("From")),

                          DataColumn(label: Text("To")),

                          DataColumn(label: Text("Status")),
                        ],

                        rows:
                            employeeHistory.map<DataRow>((e) {
                              Color statusColor =
                                  e["status"] == "approved"
                                      ? Colors.green
                                      : e["status"] == "rejected"
                                      ? Colors.red
                                      : Colors.orange;

                              return DataRow(
                                cells: [
                                  DataCell(Text(e["leave_type"])),

                                  DataCell(Text(e["from_date"])),

                                  DataCell(Text(e["to_date"])),

                                  DataCell(
                                    Text(
                                      e["status"],

                                      style: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          SizedBox(
            width: 120,

            child: Text(
              "$title :",

              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////////
  /// TABLE
  //////////////////////////////////////////////////////
  Widget buildTable(String title, List list, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),

        const SizedBox(height: 5),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text("Name")),
              DataColumn(label: Text("From")),
              DataColumn(label: Text("To")),
              DataColumn(label: Text("Type")),
            ],
            rows:
                list
                    .map<DataRow>(
                      (e) => DataRow(
                        cells: [
                          DataCell(Text(e["name"] ?? "Employee")),

                          DataCell(Text(e["from_date"])),

                          DataCell(Text(e["to_date"])),

                          DataCell(Text(e["leave_type"])),
                        ],
                      ),
                    )
                    .toList(),
          ),
        ),
      ],
    );
  }

  //////////////////////////////////////////////////////
  /// CARD (HOVER + RESPONSIVE)
  //////////////////////////////////////////////////////
  Widget buildCard(Map leave, bool isMobile) {
    bool hover = false;

    return StatefulBuilder(
      builder: (context, setHover) {
        return MouseRegion(
          onEnter: (_) => setHover(() => hover = true),
          onExit: (_) => setHover(() => hover = false),

          child: GestureDetector(
            onTap: () => showDetails(leave),

            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(14),

              transform: Matrix4.identity()..scale(hover ? 1.03 : 1),

              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors:
                      hover
                          ? [Colors.deepPurple, Colors.blue]
                          : [Color(0xff36d1dc), Color(0xff5b86e5)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(blurRadius: hover ? 15 : 5, color: Colors.black12),
                ],
              ),

              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,

                    backgroundColor: Colors.white,

                    backgroundImage:
                        leave["photo"] != null &&
                                leave["photo"].toString().isNotEmpty
                            ? NetworkImage("$baseUrl/uploads/${leave["photo"]}")
                            : null,

                    child:
                        leave["photo"] == null ||
                                leave["photo"].toString().isEmpty
                            ? Text((leave["name"] ?? "E")[0].toUpperCase())
                            : null,
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          leave["name"] ?? "Employee",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          leave["leave_type"],
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  const Icon(Icons.arrow_forward, color: Colors.white),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();

    fetchLeaves();
  }

  //////////////////////////////////////////////////////
  /// MAIN UI
  //////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      backgroundColor: const Color(0xffeef2f7),

      appBar: AppBar(
        title: const Text("Leave Applications"),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AdminHomePage()),
            );
          },
        ),
      ),

      body: Center(
        child: Container(
          width: isMobile ? double.infinity : 700,
          padding: const EdgeInsets.all(16),

          child: ListView(
            children:
                getUniqueEmployeeLeaves()
                    .map((e) => buildCard(e, isMobile))
                    .toList(),
          ),
        ),
      ),
    );
  }
}
