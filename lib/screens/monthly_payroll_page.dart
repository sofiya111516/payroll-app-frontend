import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl =
    "http://127.0.0.1:5000";

class MonthlyPayrollPage extends StatefulWidget {
  const MonthlyPayrollPage({super.key});

  @override
  State<MonthlyPayrollPage> createState() =>
      _MonthlyPayrollPageState();
}

class _MonthlyPayrollPageState
    extends State<MonthlyPayrollPage> {

  List payrollData = [];

  bool isLoading = true;

  double getTotalExpense() {

  return payrollData.fold(

    0.0,

    (double sum, item) =>

        sum + (item["expense"] as num).toDouble(),
  );
}

int getTotalEmployees() {

  return payrollData.fold(

    0,

    (int sum, item) =>

        sum + (item["employees"] as int),
  );
}


  Future<void> loadPayroll() async {

    try {

      final response = await http.get(

        Uri.parse(

          "$baseUrl/monthly_payroll?"
          "month=${DateTime.now().month}&"
          "year=${DateTime.now().year}"

        ),
      );

      if (response.statusCode == 200) {

        setState(() {

          payrollData =
              jsonDecode(response.body);

          isLoading = false;
        });
      }

    } catch (e) {

      print(e);
    }
  }

  @override
  void initState() {

    super.initState();

    loadPayroll();
  }


  Future<void> downloadPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              pw.Text(
                "Monthly Payroll Report",
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 20),

              pw.Table.fromTextArray(
                headers: [
                  "Department",
                  "Employees",
                  "Expense",
                  "Per Employee"
                ],
                data: payrollData.map((item) {
                  final expense =
                      (item["expense"] as num).toDouble();
                  final employees =
                      item["employees"] as int;
                  final costPerEmp = employees == 0

    ? 0

    : expense / employees;

                  return [
                    item["department"],
                    employees.toString(),
                    "₹ ${expense.toStringAsFixed(0)}",
                    "₹ ${costPerEmp.toStringAsFixed(0)}",
                  ];
                }).toList(),
              ),

              pw.SizedBox(height: 20),

              pw.Text(
                "Total Expense: ₹ ${getTotalExpense().toStringAsFixed(0)}",
                style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
  

  @override
  Widget build(BuildContext context) {
    final totalExpense = getTotalExpense();
    final totalEmployees = getTotalEmployees();
    final avgCost = totalEmployees == 0

    ? 0

    : totalExpense / totalEmployees;

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return WillPopScope(
  onWillPop: () async {
    return false;
  },

  child: Scaffold(
      backgroundColor: const Color(0xfff4f6f9),
      appBar: AppBar(
        title: const Text("Monthly Payroll Dashboard"),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: downloadPDF,
          )
        ],
      ),
     body: isLoading

    ? const Center(
        child: CircularProgressIndicator(),
      )

    : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                buildSummaryCard(
                    "Total Expense",
                    "Rs ${totalExpense.toStringAsFixed(0)}",
                    Icons.account_balance_wallet,
                    Colors.indigo),
                buildSummaryCard(
                    "Employees",
                    totalEmployees.toString(),
                    Icons.people,
                    Colors.green),
                buildSummaryCard(
                    "Avg Cost",
                    "Rs ${avgCost.toStringAsFixed(0)}",
                    Icons.trending_up,
                    Colors.orange),
              ],
            ),

            const SizedBox(height: 25),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Department Overview",
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 10),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: payrollData.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile ? 1 : 2,
                childAspectRatio: 3.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final item = payrollData[index];
                final expense = (item["expense"] as num).toDouble();
                final employees = item["employees"] as int;
                final costPerEmp = employees == 0

    ? 0

    : expense / employees;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 8,
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            Colors.indigo.withOpacity(0.1),
                        child: const Icon(Icons.local_hospital,
                            color: Colors.indigo),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Text(item["department"],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Text("Employees: $employees",
                                style:
                                    const TextStyle(color: Colors.grey)),
                            Text(
                                "Rs ${costPerEmp.toStringAsFixed(0)} / emp",
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey)),
                          ],
                        ),
                      ),
                      Text("Rs ${expense.toStringAsFixed(0)}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo)),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 25),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Detailed Report",
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text("Department")),
                    DataColumn(label: Text("Employees")),
                    DataColumn(label: Text("Expense")),
                    DataColumn(label: Text("Per Employee")),
                  ],
                  rows: payrollData.map((item) {
                    final expense =
                        (item["expense"] as num).toDouble();
                    final employees =
                        item["employees"] as int;
                    final costPerEmp = employees == 0

    ? 0

    : expense / employees;

                    return DataRow(cells: [
                      DataCell(Text(item["department"])),
                      DataCell(Text(employees.toString())),
                      DataCell(Text(
                          "Rs ${expense.toStringAsFixed(0)}")),
                      DataCell(Text(
                          "Rs ${costPerEmp.toStringAsFixed(0)}")),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
   ),
);
  }

  Widget buildSummaryCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(color: Colors.white70)),
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }
}