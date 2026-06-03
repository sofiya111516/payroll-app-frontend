import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;

const String baseUrl = "http://127.0.0.1:5000";

class ShiftReportPage extends StatefulWidget {
  const ShiftReportPage({super.key});

  @override
  State<ShiftReportPage> createState() => _ShiftReportPageState();
}

class _ShiftReportPageState extends State<ShiftReportPage> {
  DateTime? selectedDate;
  String searchQuery = "";

  List<Map<String, dynamic>> shiftData = [];

  bool isLoading = true;
  Future<void> loadShiftReport() async {
    try {
      String date = "";

      if (selectedDate != null) {
        date = DateFormat("yyyy-MM-dd").format(selectedDate!);
      }

      final response = await http.get(
        Uri.parse(
          "$baseUrl/shift_report?"
          "search=$searchQuery&"
          "date=$date",
        ),
      );

      if (response.statusCode == 200) {
        final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
          jsonDecode(response.body),
        );

        setState(() {
          shiftData = data;

          isLoading = false;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  String calculateHours(String inTime, String outTime) {
    final format = DateFormat("hh:mm a");
    final inDate = format.parse(inTime);
    final outDate = format.parse(outTime);

    final diff = outDate.difference(inDate);
    return "${diff.inHours}h ${diff.inMinutes % 60}m";
  }

  List<Map<String, dynamic>> get filteredData {
    return shiftData.where((item) {
      final matchesSearch = item["employee"]!.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );

      final matchesDate =
          selectedDate == null
              ? true
              : item["date"] == DateFormat("yyyy-MM-dd").format(selectedDate!);

      return matchesSearch && matchesDate;
    }).toList();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
      loadShiftReport();
    }
  }

  @override
  void initState() {
    super.initState();

    loadShiftReport();
  }

  Future<void> exportPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Table.fromTextArray(
            headers: [
              "Employee",
              "Dept",
              "Designation",
              "Date",
              "Shift",
              "In",
              "Out",
              "Hours",
            ],
            data:
                filteredData.map((e) {
                  return [
                    e["employee"],
                    e["department"],
                    e["designation"],
                    e["date"],
                    e["shift"],
                    e["in"],
                    e["out"],
                    calculateHours(e["in"]!, e["out"]!),
                  ];
                }).toList(),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // ✅ FIX BACK BUTTON ISSUE
        title: const Text("Shift Report"),
        actions: [
          IconButton(icon: const Icon(Icons.download), onPressed: exportPDF),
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
              // 🔍 FILTER BAR
              width < 600
                  ? Column(
                    children: [
                      TextField(
                        decoration: const InputDecoration(
                          hintText: "Search employee...",
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (val) {
                          setState(() {
                            searchQuery = val;
                          });

                          loadShiftReport();
                        },
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: pickDate,
                        child: const Text("Pick Date"),
                      ),
                    ],
                  )
                  : Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            hintText: "Search employee...",
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: (val) {
                            setState(() {
                              searchQuery = val;
                            });

                            loadShiftReport();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: pickDate,
                        child: const Text("Pick Date"),
                      ),
                    ],
                  ),

              const SizedBox(height: 20),

              // 📊 TABLE WITH BORDER
              // 📊 TABLE WITH BORDER
              isLoading
                  ? const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                  : Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,

                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              Colors.indigo.shade50,
                            ),
                            columnSpacing: 20,
                            columns: const [
                              DataColumn(label: Text("Employee")),
                              DataColumn(label: Text("Department")),
                              DataColumn(label: Text("Designation")),
                              DataColumn(label: Text("Date")),
                              DataColumn(label: Text("Shift")),
                              DataColumn(label: Text("In")),
                              DataColumn(label: Text("Out")),
                              DataColumn(label: Text("Hours")),
                            ],
                            rows:
                                filteredData.isEmpty
                                    ? [
                                      const DataRow(
                                        cells: [
                                          DataCell(Text("No Data")),

                                          DataCell(Text("-")),

                                          DataCell(Text("-")),

                                          DataCell(Text("-")),

                                          DataCell(Text("-")),

                                          DataCell(Text("-")),

                                          DataCell(Text("-")),

                                          DataCell(Text("-")),
                                        ],
                                      ),
                                    ]
                                    : filteredData.map((item) {
                                      return DataRow(
                                        cells: [
                                          DataCell(Text(item["employee"]!)),
                                          DataCell(Text(item["department"]!)),
                                          DataCell(Text(item["designation"]!)),
                                          DataCell(Text(item["date"]!)),
                                          DataCell(Text(item["shift"]!)),
                                          DataCell(Text(item["in"]!)),
                                          DataCell(Text(item["out"]!)),
                                          DataCell(
                                            Text(
                                              item["in"] == "" ||
                                                      item["out"] == ""
                                                  ? "-"
                                                  : calculateHours(
                                                    item["in"],

                                                    item["out"],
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
            ],
          ),
        ),
      ),
    );
  }
}
