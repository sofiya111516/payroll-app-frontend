import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// 🔥 MODEL
class LeaveModel {
  String id; // 🔥 IMPORTANT
  String type;
  DateTime fromDate;
  DateTime toDate;
  String reason;
  String status;

  LeaveModel({
    required this.id,
    required this.type,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    this.status = "Pending",
  });
}

// 🔥 MAIN SCREEN
class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  final String baseUrl = "http://127.0.0.1:5000";
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  DateTime? fromDate;
  DateTime? toDate;

  String leaveMode = "Normal";
  String? selectedFileName;

  List myLeaves = [];
  Future<void> fetchMyLeaves() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    int userId = prefs.getInt("user_id") ?? 0;

    final response = await http.get(Uri.parse("$baseUrl/my_leaves/$userId"));

    if (response.statusCode == 200) {
      setState(() {
        myLeaves = jsonDecode(response.body);
      });
    }
  }

  Future<void> deleteLeave(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/delete_leave/$id"));

    if (response.statusCode == 200) {
      showMsg("Leave Deleted");

      fetchMyLeaves();
    }
  }

  final int officeStartHour = 9;

  // 📅 DATE PICKER
  Future<void> pickDate(bool isFrom) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          fromDate = picked;
        } else {
          toDate = picked;
        }
      });
    }
  }

  // 🔥 SUBMIT LOGIC
  Future<void> submitLeave() async {
    if (subjectController.text.isEmpty || reasonController.text.isEmpty) {
      showMsg("Fill all fields");

      return;
    }

    DateTime now = DateTime.now();

    DateTime today = DateTime(now.year, now.month, now.day);

    // 🔴 Emergency
    if (leaveMode == "Emergency") {
      if (fromDate == null || toDate == null) {
        showMsg("Select dates");

        return;
      }

      int diff = fromDate!.difference(today).inDays;

      bool isOneDayBefore = diff == 1;

      bool isTwoHourBefore = now.hour < officeStartHour - 2;

      if (!(isOneDayBefore || isTwoHourBefore)) {
        showMsg("Emergency: 1 day before OR 2 hrs before office");

        return;
      }
    }
    // 🟢 Half Day
    else if (leaveMode == "Half Day") {
      if (fromDate == null) {
        showMsg("Select date");

        return;
      }

      int diff = fromDate!.difference(today).inDays;

      if (diff > 1) {
        showMsg("Half day only today or tomorrow");

        return;
      }

      toDate = fromDate;
    }
    // 🔵 Normal
    else {
      if (fromDate == null || toDate == null) {
        showMsg("Select dates");

        return;
      }

      if (toDate!.isBefore(fromDate!)) {
        showMsg("Invalid date range");

        return;
      }

      int diff = fromDate!.difference(today).inDays;

      if (diff < 2) {
        showMsg("Apply 2 days before");

        return;
      }
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();

    int userId = prefs.getInt("user_id") ?? 0;

    print("API CALL STARTED");

    final response = await http.post(
      Uri.parse("$baseUrl/apply_leave"),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode({
        "user_id": userId,

        "leave_type": leaveMode,

        "from_date": fromDate!.toIso8601String(),

        "to_date": toDate!.toIso8601String(),

        "reason": reasonController.text,
      }),
    );

    print(response.statusCode);

    print(response.body);

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      fetchMyLeaves();

      showMsg(data["message"]);

      setState(() {
        fromDate = null;

        toDate = null;

        subjectController.clear();

        reasonController.clear();

        selectedFileName = null;
      });
    } else {
      showMsg("Failed");
    }
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // 📅 DATE UI
  Widget datePickerUI(String label, DateTime? date, bool isFrom) {
    return GestureDetector(
      onTap: () => pickDate(isFrom),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today),
            const SizedBox(width: 10),
            Text(date == null ? label : DateFormat('dd MMM yyyy').format(date)),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    fetchMyLeaves();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Leave Application"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),

      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 🔥 FORM
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 10),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: subjectController,
                          decoration: InputDecoration(
                            labelText: "Subject",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        DropdownButtonFormField(
                          initialValue: leaveMode,
                          items:
                              ["Emergency", "Normal", "Half Day"]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (val) {
                            setState(() {
                              leaveMode = val!;
                            });
                          },
                          decoration: InputDecoration(
                            labelText: "Leave Type",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        if (leaveMode == "Half Day") ...[
                          datePickerUI("Select Date", fromDate, true),
                        ] else ...[
                          datePickerUI("From Date", fromDate, true),
                          const SizedBox(height: 10),
                          datePickerUI("To Date", toDate, false),
                        ],

                        const SizedBox(height: 15),

                        TextField(
                          controller: reasonController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: "Write your reason...",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🔥 APPLY BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submitLeave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text(
                        "Apply Leave",
                        style: TextStyle(
                          color: Colors.white, // 🔥 FIX
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  ListView.builder(
                    shrinkWrap: true,

                    physics: const NeverScrollableScrollPhysics(),

                    itemCount: myLeaves.length,

                    itemBuilder: (context, index) {
                      final leave = myLeaves[index];

                      return Card(
                        child: ListTile(
                          title: Text(
                            "${leave["leave_type"]}"
                            " (${leave["status"]})",
                          ),

                          subtitle: Text(
                            "${leave["from_date"]}"
                            " → "
                            "${leave["to_date"]}",
                          ),

                          trailing:
                              leave["status"] == "pending"
                                  ? IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),

                                    onPressed: () {
                                      deleteLeave(leave["id"]);
                                    },
                                  )
                                  : null,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
