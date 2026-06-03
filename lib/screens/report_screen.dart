import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';

import 'package:printing/printing.dart';

import 'package:pdf/widgets.dart' as pw;

class ReportScreen extends StatefulWidget {
  final int? employeeId;

  final int? selectedMonth;

  final int? selectedYear;

  final bool isAdmin;

  const ReportScreen({
    super.key,

    this.employeeId,

    this.selectedMonth,

    this.selectedYear,

    this.isAdmin = false,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String selectedRange = "1M";
  String? selectedMonth;
  List<dynamic> reportData = [];

  List<dynamic> monthsData = [];

  double totalSalary = 0;

  double totalOt = 0;

  int totalLeaves = 0;

  bool loading = true;

  int userId = 0;

  int selectedMonthNumber = 0;

  int selectedYear = 0;

  bool showingDetailedReport = false;

  @override
  void initState() {
    super.initState();

    loadReport();
  }

  Future<void> loadRangeData(int months) async {
    setState(() {
      loading = true;

      reportData = [];
    });
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      userId = widget.employeeId ?? prefs.getInt("user_id") ?? 0;

      final monthsResponse = await http.get(
        Uri.parse("http://127.0.0.1:5000/range_months/$userId/$months"),
      );

      final summaryResponse = await http.get(
        Uri.parse("http://127.0.0.1:5000/range_summary/$userId/$months"),
      );

      if (monthsResponse.statusCode == 200 &&
          summaryResponse.statusCode == 200) {
        final monthsJson = jsonDecode(monthsResponse.body);

        final summaryJson = jsonDecode(summaryResponse.body);

        setState(() {
          reportData = monthsJson;

          totalSalary = (summaryJson["salary"] ?? 0).toDouble();

          totalOt = (summaryJson["ot"] ?? 0).toDouble();

          totalLeaves = summaryJson["leaves"] ?? 0;

          loading = false;

          showingDetailedReport = false;

          selectedMonth = null;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> loadReport({int? month, int? year}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      userId = widget.employeeId ?? prefs.getInt("user_id") ?? 0;
      DateTime now = DateTime.now();

      int selectedMonthNumber = month ?? widget.selectedMonth ?? now.month;

      int selectedYear = year ?? widget.selectedYear ?? now.year;

      final reportResponse = await http.get(
        Uri.parse(
          "http://127.0.0.1:5000/monthly_report/$userId/$selectedMonthNumber/$selectedYear",
        ),
      );

      final dashboardResponse = await http.get(
        Uri.parse(
          "http://127.0.0.1:5000/dashboard/$userId/$selectedMonthNumber/$selectedYear",
        ),
      );

      if (reportResponse.statusCode == 200 &&
          dashboardResponse.statusCode == 200) {
        final report = jsonDecode(reportResponse.body);

        final dashboard = jsonDecode(dashboardResponse.body);

        setState(() {
          reportData = report;

          totalSalary = (dashboard["salary"] ?? 0).toDouble();

          totalOt = (dashboard["ot_hours"] ?? 0).toDouble();

          totalLeaves = dashboard["leaves"] ?? 0;

          loading = false;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    var data = reportData;
    double width = MediaQuery.of(context).size.width;
    return WillPopScope(
      onWillPop: () async {
        return false;
      },

      child: Scaffold(
        backgroundColor: Colors.grey[100],
        body: Column(
          children: [
            // 🔥 HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 35, 10, 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.blue],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      // 🔥 DETAILED MONTH REPORT
                      if (showingDetailedReport) {
                        setState(() {
                          selectedMonth = null;

                          showingDetailedReport = false;
                        });

                        if (selectedRange == "3M") {
                          loadRangeData(3);
                        } else if (selectedRange == "6M") {
                          loadRangeData(6);
                        } else if (selectedRange == "1Y") {
                          loadRangeData(12);
                        }
                      }
                      // 🔥 NORMAL BACK
                      else {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  Text(
                    selectedMonth ?? "Reports",

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Spacer(),

                  if (widget.isAdmin)
                    IconButton(
                      onPressed: printDetailedReport,
                      icon: const Icon(Icons.print, color: Colors.white),
                    ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔥 FILTER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children:
                          ["1M", "3M", "6M", "1Y"].map((e) {
                            return ChoiceChip(
                              label: Text(e),
                              selected: selectedRange == e,
                              selectedColor: Colors.deepPurple,
                              labelStyle: TextStyle(
                                color:
                                    selectedRange == e
                                        ? Colors.white
                                        : Colors.black,
                              ),
                              onSelected: (_) async {
                                setState(() {
                                  selectedRange = e;

                                  selectedMonth = null;
                                });

                                if (e == "1M") {
                                  loadReport();
                                } else if (e == "3M") {
                                  loadRangeData(3);
                                } else if (e == "6M") {
                                  loadRangeData(6);
                                } else {
                                  loadRangeData(12);
                                }
                              },
                            );
                          }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // 🔥 SUMMARY
                    Row(
                      children: [
                        Expanded(
                          child: modernCard(
                            "Salary",

                            "Rs ${totalSalary.toStringAsFixed(0)}",

                            Icons.currency_rupee,

                            Colors.purple,
                          ),
                        ),

                        Expanded(
                          child: modernCard(
                            "OT",

                            totalOt > 0 ? "${totalOt.toInt()}h" : "-",

                            Icons.flash_on,

                            Colors.orange,
                          ),
                        ),

                        Expanded(
                          child: modernCard(
                            "Leaves",

                            "$totalLeaves",

                            Icons.event,

                            Colors.red,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Text(
                      showingDetailedReport || selectedRange == "1M"
                          ? "Detailed Report"
                          : "Payroll Cycles",

                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 10),

                    // 🔥 TABLE
                    if (selectedRange == "1M" || showingDetailedReport)
                      buildTable(data)
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          return Card(
                            child: ListTile(
                              title: Text(data[index]["month"]),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: () async {
                                setState(() {
                                  selectedMonth = data[index]["month"];

                                  selectedMonthNumber =
                                      data[index]["month_number"];

                                  selectedYear = data[index]["year"];

                                  showingDetailedReport = true;
                                });

                                await loadReport(
                                  month: selectedMonthNumber,
                                  year: selectedYear,
                                );

                                final dashboardResponse = await http.get(
                                  Uri.parse(
                                    "http://127.0.0.1:5000/dashboard/$userId/$selectedMonthNumber/$selectedYear",
                                  ),
                                );

                                if (dashboardResponse.statusCode == 200) {
                                  final dashboard = jsonDecode(
                                    dashboardResponse.body,
                                  );

                                  setState(() {
                                    totalSalary =
                                        (dashboard["salary"] ?? 0).toDouble();

                                    totalOt =
                                        (dashboard["ot_hours"] ?? 0).toDouble();

                                    totalLeaves = dashboard["leaves"] ?? 0;
                                  });
                                }
                              },
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 TABLE
  Widget buildTable(List<dynamic> data) {
    double width = MediaQuery.of(context).size.width;

    return Center(
      child: Container(
        width: width > 1200 ? 1100 : width * 0.95,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            tableCellRow(["Date", "P/A", "Day", "Hours", "OT"], isHeader: true),

            ...data.map((item) {
              String date = item["date"]?.toString() ?? "";

              String hours = item["hours"]?.toString() ?? "";

              String day = item["day"]?.toString() ?? "-";

              String ot = item["ot"]?.toString() ?? "-";

              String status = item["status"]?.toString() ?? "A";

              if (ot == "0") {
                ot = "-";
              }

              return tableCellRow([date, status, day, hours, ot]);
            }),
          ],
        ),
      ),
    );
  }

  // 🔥 TABLE ROW
  Widget tableCellRow(List<String> cells, {bool isHeader = false}) {
    return Row(
      children: List.generate(cells.length, (i) {
        return Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              border: Border(
                right: BorderSide(color: Colors.black26),
                bottom: BorderSide(color: Colors.black26),
              ),
            ),
            child:
                isHeader
                    ? Text(
                      cells[i],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    )
                    : i == 1
                    ? Text(
                      cells[i],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            cells[i] == "P"
                                ? Colors.green
                                : cells[i] == "A"
                                ? Colors.red
                                : cells[i] == "W"
                                ? Colors.orange
                                : Colors.black,
                      ),
                    )
                    : Text(cells[i]),
          ),
        );
      }),
    );
  }

  Future<void> printDetailedReport() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            children: [
              pw.Text(
                "Employee Monthly Report",

                style: pw.TextStyle(
                  fontSize: 22,

                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 20),

              pw.Text("Salary : Rs ${totalSalary.toStringAsFixed(0)}"),

              pw.Text("OT : ${totalOt.toStringAsFixed(0)}h"),

              pw.Text("Leaves : $totalLeaves"),

              pw.SizedBox(height: 20),

              pw.Table(
                border: pw.TableBorder.all(),

                children: [
                  pw.TableRow(
                    children:
                        ["Date", "P/A", "Day", "Hours", "OT"]
                            .map(
                              (e) => pw.Padding(
                                padding: const pw.EdgeInsets.all(6),

                                child: pw.Center(child: pw.Text(e)),
                              ),
                            )
                            .toList(),
                  ),

                  ...reportData.map((item) {
                    return pw.TableRow(
                      children:
                          [
                                "${item["date"]}",

                                "${item["status"]}",

                                "${item["day"]}",

                                "${item["hours"]}",

                                "${item["ot"]}",
                              ]
                              .map(
                                (e) => pw.Padding(
                                  padding: const pw.EdgeInsets.all(6),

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

  Widget modernCard(String t, String v, IconData i, Color c) {
    return Container(
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(i, color: c),
          Text(t),
          Text(v, style: TextStyle(color: c, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
