import 'package:flutter/material.dart';
import '../employee.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;

class EmployeeDetail extends StatefulWidget {
  final Employee emp;

  const EmployeeDetail({super.key, required this.emp});

  @override
  State<EmployeeDetail> createState() => _EmployeeDetailState();
}

class _EmployeeDetailState extends State<EmployeeDetail> {
  int selectedMonths = 1;

  double calculateFinalSalary() {
    double perDay = widget.emp.salary / 30;
    double leaveDeduction = widget.emp.leaves * perDay;
    double overtimePay = widget.emp.overtimeHours * 200;

    return widget.emp.salary + overtimePay - leaveDeduction;
  }

  /// PRINT
  Future<void> printReport() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Padding(
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Employee Report",
                  style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold)),

              pw.SizedBox(height: 20),

              pw.Text("Name: ${widget.emp.name}"),
              pw.Text("Bank: ${widget.emp.bank}"),
              pw.Text("Account: ${widget.emp.accountNo}"),

              pw.SizedBox(height: 15),

              pw.Text("Salary: ₹${widget.emp.salary}"),
              pw.Text("Leaves: ${widget.emp.leaves} Days"),
              pw.Text("Overtime: ${widget.emp.overtimeHours} Hours"),

              pw.Divider(),

              pw.Text(
                "Final Salary: ₹${calculateFinalSalary().toStringAsFixed(0)}",
                style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    double finalSalary = calculateFinalSalary();

    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),

      appBar: AppBar(
        title: const Text("Employee Detail"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Center(
          child: SizedBox(
            width: isMobile ? double.infinity : 800, // 🔥 WIDTH FIX

            child: Column(
              children: [

                /// 🔷 PROFILE CARD
                Container(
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
                        child: Text(widget.emp.name[0]),
                      ),
                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.emp.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            Text(widget.emp.bank,
                                style: const TextStyle(color: Colors.white70)),
                            Text(widget.emp.accountNo,
                                style: const TextStyle(color: Colors.white60)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// 🔷 MONTH DROPDOWN
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: DropdownButton<int>(
                    value: selectedMonths,
                    isExpanded: true,
                    underline: Container(),
                    items: [1, 2, 3, 6, 9, 12]
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text("$e Months"),
                            ))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        selectedMonths = v!;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 20),

                /// 🔷 SALARY BOX
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text("Salary Breakdown",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),

                      const SizedBox(height: 20),

                      buildRow("Base Salary", "₹${widget.emp.salary}"),
                      buildRow("Leaves", "${widget.emp.leaves} Days"), // ✅ FIX
                      buildRow("Overtime", "${widget.emp.overtimeHours} Hours"), // ✅ FIX

                      const Divider(height: 30),

                      Text(
                        "Final Salary: ₹${finalSalary.toStringAsFixed(0)}",
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green),
                      ),

                      const SizedBox(height: 20),

                      /// 🔥 PRINT BUTTON FIX
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: printReport,
                          icon: const Icon(Icons.print, color: Colors.white),
                          label: const Text(
                            "Print Report",
                            style: TextStyle(color: Colors.white), // ✅ FIX
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.all(14),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔷 ROW FIXED
  Widget buildRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(value), // ✅ STRING VALUE
        ],
      ),
    );
  }
}