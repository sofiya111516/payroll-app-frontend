import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../employee.dart';

class PayReceiptPage extends StatefulWidget {
  const PayReceiptPage({super.key});

  @override
  State<PayReceiptPage> createState() => _PayReceiptPageState();
}

class _PayReceiptPageState extends State<PayReceiptPage> {
  Employee? selectedEmployee;
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  List<Employee> employees = [];

  /// 🔥 SALARY LOGIC
  double calculateSalary(Employee emp) {
    double perDay = emp.salary / emp.totalWorkingDays;
    double earned = emp.presentDays * perDay;
    double overtimePay = emp.overtimeHours * 200;
    return earned + overtimePay;
  }

  pw.Document buildPdf(Employee emp) {
    final totalPay = calculateSalary(emp);

    return pw.Document()..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build:
            (context) => pw.Padding(
              padding: const pw.EdgeInsets.all(24),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "PAY SLIP",
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),

                  pw.SizedBox(height: 10),

                  pw.Text("Name: ${emp.name}"),
                  pw.Text("Designation: ${emp.designation}"),
                  pw.Text("Month: $selectedMonth/$selectedYear"),

                  pw.SizedBox(height: 20),

                  pw.Table(
                    border: pw.TableBorder.all(),
                    children: [
                      row("Basic Salary", "Rs. ${emp.salary}"),
                      row("Present Days", "${emp.presentDays}"),
                      row("Overtime", "${emp.overtimeHours}"),
                      row("Net Salary", "Rs. ${totalPay.toStringAsFixed(0)}"),
                    ],
                  ),
                ],
              ),
            ),
      ),
    );
  }

  pw.TableRow row(String t, String v) {
    return pw.TableRow(
      children: [
        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(t)),
        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(v)),
      ],
    );
  }

  Future<void> printPdf() async {
    if (selectedEmployee == null) return;

    final pdf = buildPdf(selectedEmployee!);

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  Future<void> downloadPdf() async {
    if (selectedEmployee == null) return;

    final pdf = buildPdf(selectedEmployee!);

    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/${selectedEmployee!.name}_payslip.pdf");

    await file.writeAsBytes(await pdf.save());

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Saved to: ${file.path}")));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    bool isMobile = width < 600;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isMobile ? double.infinity : 600,
          ),

          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<Employee>(
                  hint: const Text("Select Employee"),
                  initialValue: selectedEmployee,
                  items:
                      employees.map((e) {
                        return DropdownMenuItem(value: e, child: Text(e.name));
                      }).toList(),
                  onChanged: (v) {
                    setState(() {
                      selectedEmployee = v;
                    });
                  },
                ),

                const SizedBox(height: 10),

                DropdownButtonFormField<int>(
                  initialValue: selectedMonth,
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
                  onChanged: (v) => setState(() => selectedMonth = v!),
                ),

                const SizedBox(height: 20),

                if (selectedEmployee != null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Total Salary: Rs. ${calculateSalary(selectedEmployee!).toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: printPdf,
                        icon: const Icon(Icons.print),
                        label: const Text("Print"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: downloadPdf,
                        icon: const Icon(Icons.download),
                        label: const Text("Download"),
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
