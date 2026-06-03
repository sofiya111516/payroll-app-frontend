import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:intl/intl.dart';

const String baseUrl = "http://127.0.0.1:5000";

class AbsenteeCalendarPage extends StatefulWidget {
  const AbsenteeCalendarPage({super.key});

  @override
  State<AbsenteeCalendarPage> createState() => _AbsenteeCalendarPageState();
}

class _AbsenteeCalendarPageState extends State<AbsenteeCalendarPage> {
  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();

  String selectedDepartment = "All";

  List<Map<String, dynamic>> absentees = [];

  bool isLoading = true;

  DateTime _normalize(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  Future<void> loadAbsentees() async {
    try {
      String date = DateFormat("yyyy-MM-dd").format(selectedDay);

      final response = await http.get(
        Uri.parse(
          "$baseUrl/absentee_calendar?"
          "date=$date&"
          "department=$selectedDepartment",
        ),
      );

      if (response.statusCode == 200) {
        final data = List<Map<String, dynamic>>.from(jsonDecode(response.body));

        setState(() {
          absentees = data;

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

    loadAbsentees();
  }

  void showEmployeeDetails(Map<String, dynamic> emp) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text(emp["name"]!),
            content: Text("Department: ${emp["department"]}"),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          width:
              MediaQuery.of(context).size.width < 1000 ? double.infinity : 900,
          padding: const EdgeInsets.all(16),

          child: SingleChildScrollView(
            child: ListView(
              shrinkWrap: true,

              physics: const NeverScrollableScrollPhysics(),
              children: [
                Card(
                  child: TableCalendar(
                    firstDay: DateTime.utc(2020),
                    lastDay: DateTime.utc(2030),
                    focusedDay: focusedDay,
                    enabledDayPredicate: (day) {
                      return !day.isAfter(DateTime.now());
                    },
                    selectedDayPredicate: (d) => isSameDay(selectedDay, d),

                    onDaySelected: (s, f) {
                      setState(() {
                        selectedDay = s;

                        focusedDay = f;
                      });

                      loadAbsentees();
                    },
                  ),
                ),

                const SizedBox(height: 20),

                DropdownButton<String>(
                  value: selectedDepartment,
                  items:
                      [
                            "All",
                            "Reception",
                            "Account",
                            "Nursing",
                            "Housekeeping",
                            "OT",
                            "Other",
                          ]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                  onChanged: (v) {
                    setState(() {
                      selectedDepartment = v!;
                    });

                    loadAbsentees();
                  },
                ),

                const SizedBox(height: 20),

                Card(
                  child:
                      isLoading
                          ? const Padding(
                            padding: EdgeInsets.all(30),

                            child: Center(child: CircularProgressIndicator()),
                          )
                          : Column(
                            children:
                                absentees.isEmpty
                                    ? [
                                      const Padding(
                                        padding: EdgeInsets.all(16),

                                        child: Text("No absentees"),
                                      ),
                                    ]
                                    : absentees.map((emp) {
                                      return ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              emp["status"] == "leave"
                                                  ? Colors.green
                                                  : Colors.red,

                                          child: Text(
                                            emp["name"][0].toUpperCase(),

                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),

                                        title: Text(emp["name"]),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [
                                            Text(
                                              "${emp["department"]} • "
                                              "${emp["designation"]}",
                                            ),

                                            const SizedBox(height: 4),

                                            Text(
                                              emp["status"] == "leave"
                                                  ? "On Leave"
                                                  : "Absent",

                                              style: TextStyle(
                                                color:
                                                    emp["status"] == "leave"
                                                        ? Colors.green
                                                        : Colors.red,

                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),

                                        trailing: Text(emp["shift"]),

                                        onTap: () => showEmployeeDetails(emp),
                                      );
                                    }).toList(),
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
