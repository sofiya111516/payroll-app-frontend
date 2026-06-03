import 'package:flutter/material.dart';
import '../employee.dart';
import 'employee_detail.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ViewEmployeePage extends StatefulWidget {
  const ViewEmployeePage({super.key});

  @override
  State<ViewEmployeePage> createState() => _ViewEmployeePageState();
}

class _ViewEmployeePageState extends State<ViewEmployeePage> {
  final String baseUrl = "http://127.0.0.1:5000";

  List<Employee> employees = [];

  String search = "";
  String selectedRole = "All";

  Future<void> fetchEmployees() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/employees"));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        setState(() {
          employees = data.map<Employee>((e) => Employee.fromJson(e)).toList();
        });
      }
    } catch (e) {
      print(e);
    }
  }

  List<Employee> get filteredList {
    return employees.where((e) {
      final matchSearch = e.name.toLowerCase().contains(search.toLowerCase());

      final matchRole = selectedRole == "All" || e.department == selectedRole;

      return matchSearch && matchRole;
    }).toList();
  }

  Widget filterBtn(String role) {
    bool active = selectedRole == role;

    return GestureDetector(
      onTap: () => setState(() => selectedRole = role),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 5,
        ), // compact
        decoration: BoxDecoration(
          color: active ? Colors.deepPurple : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          role,
          style: TextStyle(
            fontSize: 12,
            color: active ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    fetchEmployees();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650), // 🔥 WIDTH FIX

          child: Padding(
            padding: const EdgeInsets.all(12), // 🔥 less padding

            child: Column(
              children: [
                /// SEARCH
                TextField(
                  onChanged: (v) => setState(() => search = v),
                  decoration: InputDecoration(
                    hintText: "Search employee...",
                    prefixIcon: const Icon(Icons.search),
                    isDense: true, // 🔥 compact
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// FILTER
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    filterBtn("All"),
                    filterBtn("Reception"),
                    filterBtn("Account"),
                    filterBtn("Nursing"),
                    filterBtn("Housekeeping"),
                  ],
                ),

                const SizedBox(height: 12),

                /// LIST
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final emp = filteredList[index];

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EmployeeDetail(emp: emp),
                            ),
                          ).then((_) {
                            setState(() {});
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(10), // compact
                          decoration: BoxDecoration(
                            color: Colors.deepPurple,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,

                                backgroundColor: Colors.white,

                                backgroundImage:
                                    emp.photoUrl.isNotEmpty
                                        ? NetworkImage(emp.photoUrl)
                                        : null,

                                child:
                                    emp.photoUrl.isEmpty
                                        ? Text(emp.name[0].toUpperCase())
                                        : null,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  emp.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),

                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  size: 20,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  setState(() {
                                    employees.remove(emp);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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
