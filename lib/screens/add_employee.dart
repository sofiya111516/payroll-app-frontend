import 'package:flutter/material.dart';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

class AddEmployeePage extends StatefulWidget {
  const AddEmployeePage({super.key});

  @override
  State<AddEmployeePage> createState() => _AddEmployeePageState();
}

class _AddEmployeePageState extends State<AddEmployeePage>
    with SingleTickerProviderStateMixin {

  final _formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final salary = TextEditingController();

  String role = "Employee";
  String shift = "Morning";
  DateTime? joiningDate;

  String empId = "";
  String password = "";

  String? aadharFile;
  String? panFile;
  String? resumeFile;
  String? photoFile;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void generateCredentials() {
    final random = Random();
    empId = "EMP${random.nextInt(9999)}";
    password = "Pass${random.nextInt(9999)}";
  }

  void pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        joiningDate = picked;
      });
    }
  }

  /// ✅ FIXED FILE PICKER FUNCTION
  Future<void> pickFile(String type) async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.any,
    );

    if (result != null) {
      setState(() {
        if (type == "aadhar") aadharFile = result.files.single.name;
        if (type == "pan") panFile = result.files.single.name;
        if (type == "resume") resumeFile = result.files.single.name;
        if (type == "photo") photoFile = result.files.single.name;
      });
    }
  }

  void saveEmployee() {
    if (_formKey.currentState!.validate()) {
      generateCredentials();

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Employee Created"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("ID: $empId"),
              Text("Password: $password"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            )
          ],
        ),
      );
    }
  }

  Widget buildField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: label == "Phone"
            ? TextInputType.number
            : label == "Email"
                ? TextInputType.emailAddress
                : label == "Salary"
                    ? TextInputType.number
                    : TextInputType.text,
        inputFormatters: label == "Phone"
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        validator: (val) {
          if (val == null || val.isEmpty) {
            return "$label is required";
          }

          if (label == "Full Name") {
            if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(val)) {
              return "Enter valid name";
            }
          }

          if (label == "Email") {
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
                .hasMatch(val)) {
              return "Enter valid email";
            }
          }

          if (label == "Phone") {
            if (!RegExp(r'^[0-9]{10}$').hasMatch(val)) {
              return "Enter 10 digit number";
            }
          }

          if (label == "Salary") {
            if (!RegExp(r'^[0-9]+$').hasMatch(val)) {
              return "Enter valid salary";
            }
          }

          return null;
        },
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget buildDropdown(String label, String value, List<String> items,
      Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget uploadTileUI(String title, String? fileName, String type) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.upload_file),
        title: Text(title),
        subtitle: Text(fileName ?? "No file selected"),
        trailing: ElevatedButton(
          onPressed: () => pickFile(type),
          child: const Text("Upload"),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Add Employee"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Card(
                margin: const EdgeInsets.symmetric(vertical: 20),
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        buildField(name, "Full Name", Icons.person),
                        buildField(email, "Email", Icons.email),
                        buildField(phone, "Phone", Icons.phone),
                        buildField(address, "Address", Icons.location_on),
                        buildField(salary, "Salary", Icons.currency_rupee),

                        buildDropdown("Role", role,
                            ["Employee", "Manager", "HR"], (val) {
                          if (val != null) setState(() => role = val);
                        }),

                        buildDropdown("Shift", shift,
                            ["Morning", "Evening", "Night"], (val) {
                          if (val != null) setState(() => shift = val);
                        }),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                joiningDate == null
                                    ? "Select Joining Date"
                                    : joiningDate.toString().split(" ")[0],
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: pickDate,
                              icon: const Icon(Icons.calendar_today),
                              label: const Text("Pick Date"),
                            )
                          ],
                        ),

                        const SizedBox(height: 20),

                        uploadTileUI("Aadhar", aadharFile, "aadhar"),
                        uploadTileUI("PAN", panFile, "pan"),
                        uploadTileUI("Resume", resumeFile, "resume"),
                        uploadTileUI("Photo", photoFile, "photo"),

                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: saveEmployee,
                            child: const Text("Save Employee"),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}