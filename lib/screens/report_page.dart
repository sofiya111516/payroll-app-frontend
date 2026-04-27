import 'package:flutter/material.dart';
import '../employee.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {

  int selectedMonths = 1;

  List<Employee> employees = [
    Employee(
        name: "Rahul",
        bank: "SBI",
        accountNo: "123456",
        salary: 20000,
        leaves: 2,
        overtimeHours: 10),
    Employee(
        name: "Amit",
        bank: "HDFC",
        accountNo: "987654",
        salary: 18000,
        leaves: 1,
        overtimeHours: 5),
  ];

  List<Employee> filteredList = [];

  @override
  void initState() {
    filteredList = employees;
    super.initState();
  }

  void searchEmployee(String value) {
    setState(() {
      filteredList = employees
          .where((e) =>
          e.name.toLowerCase().contains(value.toLowerCase()))
          .toList();
    });
  }

  double calculateFinalSalary(Employee emp) {
    double perDay = emp.salary / 30;

    double leaveDeduction = (emp.leaves * selectedMonths) * perDay;
    double overtimePay = (emp.overtimeHours * selectedMonths) * 200;

    return (emp.salary * selectedMonths) +
        overtimePay -
        leaveDeduction;
  }

  /// PRINT
  Future<void> printReport() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          children: [
            pw.Text("Employee Report",
                style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold)),

            pw.SizedBox(height: 10),

            pw.Table(
              border: pw.TableBorder.all(),
              children: [

                pw.TableRow(
                  children: [
                    "Name","Bank","Account","Salary",
                    "Leaves","OT","Final"
                  ].map((e) => pw.Padding(
                    padding: const pw.EdgeInsets.all(6),
                    child: pw.Center(child: pw.Text(e)),
                  )).toList(),
                ),

                ...filteredList.map((emp) => pw.TableRow(
                  children: [
                    emp.name,
                    emp.bank,
                    emp.accountNo,
                    "₹${emp.salary * selectedMonths}",
                    "${emp.leaves * selectedMonths}",
                    "${emp.overtimeHours * selectedMonths}",
                    "₹${calculateFinalSalary(emp).toStringAsFixed(0)}",
                  ].map((e) => pw.Padding(
                    padding: const pw.EdgeInsets.all(6),
                    child: pw.Center(child: pw.Text(e)),
                  )).toList(),
                ))
              ],
            )
          ],
        ),
      ),
    );

    await Printing.layoutPdf(
        onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: const Color(0xffeef1f7),

      body: SafeArea(
        child: Center(
          child: Container(
            width: isMobile ? double.infinity : 850,
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [

                /// HEADER
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Employee Reports",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    printButton(),
                  ],
                ),

                const SizedBox(height: 12),

                /// FILTER + SEARCH
                isMobile
                    ? Column(
                  children: [
                    dropdownWidget(),
                    const SizedBox(height: 8),
                    searchWidget(),
                  ],
                )
                    : Row(
                  children: [
                    SizedBox(
                        width: 180,
                        child: dropdownWidget()),
                    const SizedBox(width: 10),
                    Expanded(child: searchWidget()),
                  ],
                ),

                const SizedBox(height: 12),

                /// ✅ FIXED TABLE
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: LayoutBuilder(
                      builder: (context, constraints) {

                        double tableWidth = constraints.maxWidth;

                        return DataTable(

                          /// 🔥 FINAL FIX
                          columnSpacing: tableWidth / 12,
                          horizontalMargin: 10,

                          headingRowHeight: 50,
                          dataRowHeight: 50,

                          columns: const [
                            DataColumn(label: Center(child: Text("Name"))),
                            DataColumn(label: Center(child: Text("Bank"))),
                            DataColumn(label: Center(child: Text("Account"))),
                            DataColumn(label: Center(child: Text("Salary"))),
                            DataColumn(label: Center(child: Text("Leaves"))),
                            DataColumn(label: Center(child: Text("OT"))),
                            DataColumn(label: Center(child: Text("Final"))),
                          ],

                          rows: filteredList.map((emp) {
                            return DataRow(cells: [

                              DataCell(Center(child: Text(emp.name))),

                              DataCell(Center(child: Text(emp.bank))),

                              DataCell(Center(child: Text(emp.accountNo))),

                              DataCell(Center(child: Text("₹${emp.salary}"))),

                              DataCell(Center(child: Text("${emp.leaves}"))),

                              DataCell(Center(child: Text("${emp.overtimeHours}"))),

                              DataCell(Center(
                                child: Text(
                                  "₹${calculateFinalSalary(emp).toStringAsFixed(0)}",
                                  style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold),
                                ),
                              )),
                            ]);
                          }).toList(),
                        );
                      },
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget printButton() {
    return ElevatedButton.icon(
      onPressed: printReport,
      icon: const Icon(Icons.print, color: Colors.white),
      label: const Text(
        "Print",
        style: TextStyle(color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple,
      ),
    );
  }

  Widget dropdownWidget() {
    return DropdownButtonFormField<int>(
      initialValue: selectedMonths,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      items: [1,2,3,6,9,12]
          .map((e) => DropdownMenuItem(
        value: e,
        child: Text("$e Months"),
      ))
          .toList(),
      onChanged: (v){
        setState(() {
          selectedMonths = v!;
        });
      },
    );
  }

  Widget searchWidget() {
    return TextField(
      decoration: InputDecoration(
        hintText: "Search employee...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: searchEmployee,
    );
  }
}