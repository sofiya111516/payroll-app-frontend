import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

const String baseUrl = "http://127.0.0.1:5000";

class ShiftManagementPage extends StatefulWidget {
  const ShiftManagementPage({super.key});

  @override
  State<ShiftManagementPage> createState() => _ShiftManagementPageState();
}

class _ShiftManagementPageState extends State<ShiftManagementPage> {
  String searchQuery = "";
  String selectedDept = "All";
  bool selectAll = false;
  List<Map<String, dynamic>> employees = [];

  List<String> departments = ["All"];

  String bulkShift = "General Duty (9AM-5PM)";

  final List<String> shifts = [
    "General Duty (9AM-5PM)",

    "Staff Duty 1 (8AM-3PM)",

    "Staff Duty 2 (3PM-10PM)",

    "RMO Duty (10PM-8AM)",

    "Reception Duty 1 (10AM-3PM)",

    "Reception Duty 2 (3PM-10PM)",

    "Other",
  ];
  // 🔍 FILTER
  List<Map<String, dynamic>> get filteredEmployees {
    return employees.where((e) {
      final matchesSearch = e["name"].toLowerCase().contains(
        searchQuery.toLowerCase(),
      );

      final matchesDept =
          selectedDept == "All" ? true : e["dept"] == selectedDept;

      return matchesSearch && matchesDept;
    }).toList();
  }

  // 🔲 SELECT ALL
  void toggleSelectAll(bool value) {
    setState(() {
      selectAll = value;
      for (var emp in filteredEmployees) {
        emp["selected"] = value;
      }
    });
  }

  Future<void> applyBulkShift() async {
    for (var emp in employees) {
      if (emp["selected"]) {
        await http.post(
          Uri.parse("$baseUrl/update_shift"),

          headers: {"Content-Type": "application/json"},

          body: jsonEncode({
            "user_id": emp["id"],

            "shift": bulkShift,

            "required_hours": 8,
          }),
        );

        emp["shift"] = bulkShift;
      }
    }

    setState(() {});
  }

  Future<void> loadEmployees() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/shift_management"));

      if (response.statusCode == 200) {
        final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
          jsonDecode(response.body),
        );

        List<String> deptList = ["All"];

        for (var emp in data) {
          emp["selected"] = false;

          if (!deptList.contains(emp["dept"])) {
            deptList.add(emp["dept"]);
          }

          // ADD THIS
          if (!shifts.contains(emp["shift"])) {
            shifts.add(emp["shift"]);
          }
        }

        setState(() {
          employees = data;

          departments = deptList;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  // 📊 SUMMARY
  int countShift(String shift) {
    return employees.where((e) => e["shift"] == shift).length;
  }

  @override
  void initState() {
    super.initState();

    loadEmployees();
  }

  // 🧾 PDF EXPORT
  Future<void> exportPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Table.fromTextArray(
            headers: ["Employee", "Department", "Shift"],
            data:
                employees.map((e) {
                  return [e["name"], e["dept"], e["shift"]];
                }).toList(),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (f) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return WillPopScope(
      onWillPop: () async {
        return false;
      },

      child: Scaffold(
        appBar: AppBar(
          title: const Text("Shift Management"),
          actions: [
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: exportPDF,
            ),
          ],
        ),

        body: Center(
          child: Container(
            width:
                width < 600
                    ? double.infinity
                    : width < 1000
                    ? 750
                    : 950,
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [
                // 🔍 FILTER
                Wrap(
                  spacing: 10,

                  runSpacing: 10,

                  crossAxisAlignment: WrapCrossAlignment.center,

                  children: [
                    SizedBox(
                      width: width < 700 ? 250 : 350,

                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: "Search employee...",
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (val) => setState(() => searchQuery = val),
                      ),
                    ),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: selectedDept,
                      items:
                          departments
                              .map(
                                (d) =>
                                    DropdownMenuItem(value: d, child: Text(d)),
                              )
                              .toList(),
                      onChanged: (val) => setState(() => selectedDept = val!),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                // 📊 SHIFT SUMMARY
                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.08),

                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        "Shift Summary",

                        style: TextStyle(
                          fontWeight: FontWeight.bold,

                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButton<String>(
                        value: shifts.first,

                        isExpanded: true,

                        items:
                            shifts.map((shift) {
                              return DropdownMenuItem(
                                value: shift,

                                child: Text("$shift (${countShift(shift)})"),
                              );
                            }).toList(),

                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 🔥 BULK SHIFT CONTROL
                Wrap(
                  spacing: 10,

                  runSpacing: 10,

                  crossAxisAlignment: WrapCrossAlignment.center,

                  children: [
                    DropdownButton<String>(
                      value: bulkShift,
                      items:
                          shifts
                              .map(
                                (s) =>
                                    DropdownMenuItem(value: s, child: Text(s)),
                              )
                              .toList(),
                      onChanged: (val) => setState(() => bulkShift = val!),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: applyBulkShift,
                      child: const Text("Apply to Selected"),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // 📊 TABLE
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),

                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),

                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,

                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,

                          child: DataTable(
                            columnSpacing: 40,

                            headingRowColor: WidgetStateProperty.all(
                              Colors.indigo.shade50,
                            ),

                            columns: [
                              DataColumn(
                                label: Checkbox(
                                  value: selectAll,

                                  onChanged: (val) => toggleSelectAll(val!),
                                ),
                              ),

                              const DataColumn(
                                label: Text(
                                  "Employee",

                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),

                              const DataColumn(
                                label: Text(
                                  "Department",

                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),

                              const DataColumn(
                                label: Text(
                                  "Shift",

                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],

                            rows:
                                filteredEmployees.map((emp) {
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Checkbox(
                                          value: emp["selected"],

                                          onChanged: (val) {
                                            setState(() {
                                              emp["selected"] = val!;
                                            });
                                          },
                                        ),
                                      ),

                                      DataCell(Text(emp["name"])),

                                      DataCell(Text(emp["dept"])),

                                      // 🎯 SHIFT DROPDOWN
                                      DataCell(
                                        DropdownButton<String>(
                                          value:
                                              shifts.contains(emp["shift"])
                                                  ? emp["shift"]
                                                  : null,

                                          underline: const SizedBox(),

                                          items:
                                              shifts.map((s) {
                                                return DropdownMenuItem(
                                                  value: s,

                                                  child: SizedBox(
                                                    width: 180,

                                                    child: Text(
                                                      s,

                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),

                                          onChanged: (val) {
                                            setState(() {
                                              emp["shift"] = val!;
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCard(String title, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),

      decoration: BoxDecoration(
        color: Colors.indigo.withOpacity(0.08),

        borderRadius: BorderRadius.circular(10),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Text(
            title,

            maxLines: 2,

            overflow: TextOverflow.ellipsis,

            textAlign: TextAlign.center,

            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),

          const SizedBox(height: 6),

          Text(
            count.toString(),

            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
