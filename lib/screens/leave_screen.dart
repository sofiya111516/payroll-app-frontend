import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/notification_service.dart';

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
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  DateTime? fromDate;
  DateTime? toDate;

  String leaveMode = "Normal";
  String? selectedFileName;

  List<LeaveModel> appliedLeaves = [];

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
  void submitLeave() {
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

    // 🔥 UNIQUE ID
    String id = DateTime.now().millisecondsSinceEpoch.toString();

    setState(() {
      appliedLeaves.add(
        LeaveModel(
          id: id,
          type: leaveMode,
          fromDate: fromDate!,
          toDate: toDate ?? fromDate!,
          reason: reasonController.text,
        ),
      );

      fromDate = null;
      toDate = null;
      subjectController.clear();
      reasonController.clear();
      selectedFileName = null;
    });

    showMsg("Leave Applied ✅");

    // 🔔 NOTIFICATION WITH ID
    NotificationService.add(
      "Application Submitted",
      TimeOfDay.now().format(context),
      id: id,
    );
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

                  // 🔥 APPLIED LEAVES
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: appliedLeaves.length,
                    itemBuilder: (context, index) {
                      final leave = appliedLeaves[index];

                      return Card(
                        child: ListTile(
                          title: Text("${leave.type} Leave"),
                          subtitle: Text(
                            "${DateFormat('dd MMM').format(leave.fromDate)} - ${DateFormat('dd MMM').format(leave.toDate)}",
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              // 🔥 REMOVE NOTIFICATION
                              NotificationService.removeById(leave.id);

                              setState(() {
                                appliedLeaves.removeAt(index);
                              });

                              // 🔔 DELETE NOTIFICATION
                              NotificationService.add(
                                "Application Withdrawn",
                                TimeOfDay.now().format(context),
                              );
                            },
                          ),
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
