import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'report_screen.dart';

const String baseUrl = "http://127.0.0.1:5000";

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  List reports = [];

  bool isLoading = false;

  TextEditingController searchController = TextEditingController();

  String selectedCategory = "All";

  int selectedMonth = DateTime.now().month;

  int selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();

    loadReports();
  }

  // ================= LOAD REPORTS =================

  Future<void> loadReports() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse(
          "$baseUrl/employee_reports?"
          "department=$selectedCategory&"
          "month=$selectedMonth&"
          "year=$selectedYear&"
          "search=${searchController.text}",
        ),
      );

      if (response.statusCode == 200) {
        setState(() {
          reports = jsonDecode(response.body);
        });
      }
    } catch (e) {
      print(e);
    }

    setState(() {
      isLoading = false;
    });
  }

  // ================= PRINT REPORT =================

  Future<void> printReport() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            children: [
              pw.Column(
                children: [
                  pw.Text(
                    "$selectedCategory Staff Report",

                    style: pw.TextStyle(
                      fontSize: 22,

                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),

                  pw.SizedBox(height: 8),

                  pw.Text(
                    "${["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"][selectedMonth - 1]} $selectedYear",

                    style: const pw.TextStyle(fontSize: 16),
                  ),
                ],
              ),

              pw.SizedBox(height: 20),

              pw.Table(
                border: pw.TableBorder.all(),

                children: [
                  pw.TableRow(
                    children:
                        ["Name", "Days", "Hours", "Leaves", "Salary"]
                            .map(
                              (e) => pw.Padding(
                                padding: const pw.EdgeInsets.all(8),

                                child: pw.Center(child: pw.Text(e)),
                              ),
                            )
                            .toList(),
                  ),

                  ...reports.map((emp) {
                    return pw.TableRow(
                      children:
                          [
                                "${emp["name"]}\n${emp["department"]} | ${emp["designation"]}",

                                "${emp["working_days"]}",

                                "${emp["hours"]}",

                                "${emp["leaves"]}",

                                emp["salary"] <= 0
                                    ? "-"
                                    : "Rs ${emp["salary"].toStringAsFixed(0)}",
                              ]
                              .map(
                                (e) => pw.Padding(
                                  padding: const pw.EdgeInsets.all(8),

                                  child: pw.Center(
                                    child: pw.Text(e.toString()),
                                  ),
                                ),
                              )
                              .toList(),
                    );
                  }),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: const Color(0xffeef1f7),

      appBar: AppBar(
        backgroundColor: Colors.deepPurple,

        title: const Text(
          "Employee Reports",

          style: TextStyle(color: Colors.white),
        ),
      ),

      body: SafeArea(
        child: Center(
          child: Container(
            width: isMobile ? double.infinity : 1000,

            padding: const EdgeInsets.all(16),

            child: Column(
              children: [
                // ================= HEADER =================
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Employee Reports",

                        style: TextStyle(
                          fontSize: 24,

                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: printReport,

                      icon: const Icon(Icons.print, color: Colors.white),

                      label: const Text(
                        "Print",

                        style: TextStyle(color: Colors.white),
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // ================= FILTERS =================
                Container(
                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Wrap(
                    spacing: 15,

                    runSpacing: 15,

                    children: [
                      SizedBox(width: 180, child: categoryDropdown()),

                      SizedBox(width: 280, child: monthYearPicker()),

                      SizedBox(width: 250, child: searchWidget()),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerLeft,

                  child: Text(
                    "$selectedCategory Staff Report",

                    style: const TextStyle(
                      fontSize: 18,

                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Expanded(
                  child:
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : Scrollbar(
                            thumbVisibility: true,

                            child: SingleChildScrollView(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,

                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 900,
                                  ),

                                  decoration: BoxDecoration(
                                    color: Colors.white,

                                    borderRadius: BorderRadius.circular(12),

                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),

                                  child: DataTable(
                                    columnSpacing: 40,

                                    headingRowHeight: 60,

                                    dataRowMinHeight: 60,

                                    dataRowMaxHeight: 70,

                                    headingRowColor: MaterialStateProperty.all(
                                      Colors.deepPurple.shade50,
                                    ),

                                    columns: const [
                                      DataColumn(label: Text("Full Name")),

                                      DataColumn(label: Text("Working Days")),

                                      DataColumn(label: Text("Hours")),

                                      DataColumn(label: Text("Leaves")),

                                      DataColumn(label: Text("Total Pay")),

                                      DataColumn(label: Text("Edit")),
                                    ],

                                    rows:
                                        reports.map<DataRow>((emp) {
                                          return DataRow(
                                            cells: [
                                              // ================= NAME =================
                                              DataCell(
                                                SizedBox(
                                                  width: 180,

                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,

                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,

                                                    children: [
                                                      Text(
                                                        emp["name"],

                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,

                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),

                                                      const SizedBox(height: 2),

                                                      Text(
                                                        "${emp["department"]} | ${emp["designation"]}",

                                                        style: TextStyle(
                                                          fontSize: 11,

                                                          color:
                                                              Colors
                                                                  .grey
                                                                  .shade600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),

                                                onTap: () {
                                                  Navigator.push(
                                                    context,

                                                    MaterialPageRoute(
                                                      builder:
                                                          (_) => ReportScreen(
                                                            employeeId:
                                                                emp["id"],

                                                            selectedMonth:
                                                                selectedMonth,

                                                            selectedYear:
                                                                selectedYear,

                                                            isAdmin: true,
                                                          ),
                                                    ),
                                                  );
                                                },
                                              ),

                                              // ================= DAYS =================
                                              DataCell(
                                                Text("${emp["working_days"]}"),
                                              ),

                                              // ================= HOURS =================
                                              DataCell(Text("${emp["hours"]}")),

                                              // ================= LEAVES =================
                                              DataCell(
                                                Text("${emp["leaves"]}"),
                                              ),

                                              // ================= SALARY =================
                                              DataCell(
                                                Text(
                                                  emp["salary"] <= 0
                                                      ? "-"
                                                      : "Rs ${emp["salary"].toStringAsFixed(0)}",

                                                  style: const TextStyle(
                                                    color: Colors.green,

                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),

                                              // ================= EDIT =================
                                              DataCell(
                                                IconButton(
                                                  onPressed: () {
                                                    editLeaves(emp);
                                                  },

                                                  icon: const Icon(
                                                    Icons.edit,
                                                    color: Colors.orange,
                                                  ),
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

  // ================= CATEGORY =================

  Widget categoryDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedCategory,

      items:
          [
            "All",

            "Reception",

            "Account",

            "Nursing",

            "Housekeeping",
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),

      onChanged: (value) {
        setState(() {
          selectedCategory = value!;
        });

        loadReports();
      },
    );
  }

  // ================= MONTH YEAR =================

  Widget monthYearPicker() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            value: selectedMonth,

            items:
                List.generate(12, (i) => i + 1)
                    .map(
                      (m) => DropdownMenuItem(
                        value: m,

                        child: Text(
                          [
                            "Jan",
                            "Feb",
                            "Mar",
                            "Apr",
                            "May",
                            "Jun",
                            "Jul",
                            "Aug",
                            "Sep",
                            "Oct",
                            "Nov",
                            "Dec",
                          ][m - 1],
                        ),
                      ),
                    )
                    .toList(),

            onChanged: (v) {
              setState(() {
                selectedMonth = v!;
              });

              loadReports();
            },
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: DropdownButtonFormField<int>(
            value: selectedYear,

            items:
                [2023, 2024, 2025, 2026]
                    .map((y) => DropdownMenuItem(value: y, child: Text("$y")))
                    .toList(),

            onChanged: (v) {
              setState(() {
                selectedYear = v!;
              });

              loadReports();
            },
          ),
        ),
      ],
    );
  }

  // ================= SEARCH =================

  Widget searchWidget() {
    return TextField(
      controller: searchController,

      decoration: const InputDecoration(
        hintText: "Search employee...",

        prefixIcon: Icon(Icons.search),
      ),

      onChanged: (value) {
        loadReports();
      },
    );
  }

  void editLeaves(dynamic emp) {
    TextEditingController controller = TextEditingController(
      text: "${emp["leaves"]}",
    );

    showDialog(
      context: context,

      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Leaves"),

          content: TextField(
            controller: controller,

            keyboardType: TextInputType.number,

            decoration: const InputDecoration(hintText: "Enter leaves"),
          ),

          actions: [
            ElevatedButton(
              onPressed: () async {
                try {
                  await http.post(
                    Uri.parse("$baseUrl/update_report_leave"),

                    headers: {"Content-Type": "application/json"},

                    body: jsonEncode({
                      "user_id": emp["id"],

                      "month": selectedMonth,

                      "year": selectedYear,

                      "adjustment": int.parse(controller.text),
                    }),
                  );

                  await loadReports();

                  setState(() {});

                  Navigator.pop(context);

                  loadReports();
                } catch (e) {
                  print(e);
                }
              },

              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }
}
