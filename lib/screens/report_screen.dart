import 'package:flutter/material.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {

  String selectedRange = "1M";

  Map<String, List<Map<String, dynamic>>> reportData = {

    "1M": [
      {"day": "1 Apr", "hours": 8},
      {"day": "2 Apr", "hours": 7},
      {"day": "3 Apr", "hours": 9},
      {"day": "4 Apr", "hours": 10},
    ],

    "3M": [
      {"day": "Jan", "hours": 210},
      {"day": "Feb", "hours": 190},
      {"day": "Mar", "hours": 220},
    ],

    "6M": [
      {"day": "Jan", "hours": 210},
      {"day": "Feb", "hours": 190},
      {"day": "Mar", "hours": 220},
      {"day": "Apr", "hours": 200},
      {"day": "May", "hours": 230},
      {"day": "Jun", "hours": 240},
    ],

    "1Y": [
      {"day": "Jan", "hours": 210},
      {"day": "Feb", "hours": 190},
      {"day": "Mar", "hours": 220},
      {"day": "Apr", "hours": 200},
      {"day": "May", "hours": 230},
      {"day": "Jun", "hours": 240},
      {"day": "Jul", "hours": 210},
      {"day": "Aug", "hours": 205},
      {"day": "Sep", "hours": 215},
      {"day": "Oct", "hours": 225},
      {"day": "Nov", "hours": 235},
      {"day": "Dec", "hours": 245},
    ],
  };

  List<Map<String, dynamic>> getData() {
    return reportData[selectedRange]!;
  }

  Map<String, dynamic> calculateTotals() {

    double salary = 0;
    double ot = 0;
    int leaves = 0;

    for (var item in getData()) {
      double h = item["hours"];
      double extra = h > 8 ? h - 8 : 0;

      if (h < 8) leaves++;

      salary += h * 100;
      ot += extra;
    }

    return {
      "salary": salary.toInt(),
      "ot": ot.toInt(),
      "leaves": leaves
    };
  }

  @override
  Widget build(BuildContext context) {

    var totals = calculateTotals();
    var data = getData();

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: Column(
        children: [

          // 🔥 COMPACT HEADER
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(10, 35, 10, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple, Colors.blue],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              children: [

                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),

                Text(
                  "Reports",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 🔥 FILTER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ["1M", "3M", "6M", "1Y"].map((e) {
                      return ChoiceChip(
                        label: Text(e),
                        selected: selectedRange == e,
                        selectedColor: Colors.deepPurple,
                        labelStyle: TextStyle(
                          color: selectedRange == e
                              ? Colors.white
                              : Colors.black,
                        ),
                        onSelected: (_) {
                          setState(() {
                            selectedRange = e;
                          });
                        },
                      );
                    }).toList(),
                  ),

                  SizedBox(height: 20),

                  // 🔥 SUMMARY CARDS
                  Row(
                    children: [
                      Expanded(child: modernCard("Salary", "₹${totals["salary"]}", Icons.currency_rupee, Colors.purple)),
                      Expanded(child: modernCard("OT", "${totals["ot"]}h", Icons.flash_on, Colors.orange)),
                      Expanded(child: modernCard("Leaves", "${totals["leaves"]}", Icons.event, Colors.red)),
                    ],
                  ),

                  SizedBox(height: 25),

                  Text("Detailed Report",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),

                  SizedBox(height: 10),

                  // 🔥 LIST
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: data.length,
                    itemBuilder: (context, index) {

                      double h = data[index]["hours"];
                      double ot = h > 8 ? h - 8 : 0;
                      double salary = h * 100;

                      return Container(
                        margin: EdgeInsets.only(bottom: 10),
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 5)
                          ],
                        ),
                        child: Row(
                          children: [

                            CircleAvatar(
                              backgroundColor: Colors.deepPurple,
                              child: Icon(Icons.calendar_today, color: Colors.white),
                            ),

                            SizedBox(width: 15),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(data[index]["day"],
                                      style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text("Hours: $h | OT: $ot"),
                                ],
                              ),
                            ),

                            Text("₹${salary.toInt()}",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green)),
                          ],
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 80),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget modernCard(String title, String value, IconData icon, Color color) {
    return Container(
      margin: EdgeInsets.all(5),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          SizedBox(height: 5),
          Text(title, style: TextStyle(fontSize: 12)),
          SizedBox(height: 5),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: color)),
        ],
      ),
    );
  }
}