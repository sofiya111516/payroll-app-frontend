import 'package:flutter/material.dart';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class AddEmployeePage extends StatefulWidget {
  const AddEmployeePage({super.key});

  @override
  State<AddEmployeePage> createState() => _AddEmployeePageState();
}

class _AddEmployeePageState extends State<AddEmployeePage> {
  final String baseUrl = "http://127.0.0.1:5000";

  final _formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final salary = TextEditingController();
  final joiningDate = TextEditingController();

  String department = "Reception";
  String designation = "Receptionist";

  // 🔥 NEW DUTY SYSTEM
  String dutyTime = "General Duty (9AM-5PM)";

  double requiredHours = 8;

  TimeOfDay? customStart;

  TimeOfDay? customEnd;

  final customDepartment = TextEditingController();
  final customDesignation = TextEditingController();
  final customHours = TextEditingController();

  String empId = "";
  String password = "";

  PlatformFile? aadharFile;
  PlatformFile? panFile;
  PlatformFile? resumeFile;
  PlatformFile? photoFile;

  /// 🔥 ID + PASSWORD
  void generateCredentials() {
    final random = Random();
    empId = "EMP${1000 + random.nextInt(9000)}";
    password = "Pass${1000 + random.nextInt(9000)}";
  }

  // 🔥 DUTY LOGIC
  void updateDuty(String value) {
    setState(() {
      dutyTime = value;

      if (value == "General Duty (9AM-5PM)") {
        requiredHours = 8;
      } else if (value == "Staff Duty 1 (8AM-3PM)") {
        requiredHours = 7;
      } else if (value == "Staff Duty 2 (3PM-10PM)") {
        requiredHours = 7;
      } else if (value == "RMO Duty (10PM-8AM)") {
        requiredHours = 10;
      } else if (value == "Reception Duty 1 (10AM-3PM)") {
        requiredHours = 5;
      } else if (value == "Reception Duty 2 (3PM-10PM)") {
        requiredHours = 7;
      } else if (value == "Other") {
        requiredHours = 0;
      }
    });
  }

  void calculateHours() {
    if (customStart != null && customEnd != null) {
      int startMinutes = customStart!.hour * 60 + customStart!.minute;

      int endMinutes = customEnd!.hour * 60 + customEnd!.minute;

      requiredHours = (endMinutes - startMinutes) / 60;

      setState(() {});
    }
  }

  Future<void> pickFile(String type) async {
    final result = await FilePicker.platform.pickFiles(withData: true);

    if (result != null) {
      setState(() {
        if (type == "aadhar") {
          aadharFile = result.files.single;
        }

        if (type == "pan") {
          panFile = result.files.single;
        }

        if (type == "resume") {
          resumeFile = result.files.single;
        }

        if (type == "photo") {
          photoFile = result.files.single;
        }
      });
    }
  }

  Future<void> saveEmployee() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    /// 🔥 JOINING DATE VALIDATION
    if (joiningDate.text.isNotEmpty) {
      DateTime selectedDate = DateTime.parse(joiningDate.text);

      DateTime now = DateTime.now();

      if (selectedDate.month != now.month || selectedDate.year != now.year) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Joining date must be from current month"),
          ),
        );

        return;
      }
    }

    /// 🔥 FILE VALIDATION

    bool checkFileName(
      PlatformFile? file,
      List<String> keywords,
      List<String> allowedExt,
    ) {
      if (file == null) return false;

      String fileName = file.name.toLowerCase();

      String ext = file.extension!.toLowerCase();

      bool validKeyword = keywords.any((k) => fileName.contains(k));

      bool validExt = allowedExt.contains(ext);

      return validKeyword && validExt;
    }

    /// 🔥 AADHAR REQUIRED
    if (aadharFile == null ||
        !checkFileName(
          aadharFile,
          ['aadhar', 'aadhaar'],
          ['pdf', 'jpg', 'jpeg', 'png'],
        )) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Upload valid Aadhar")));

      return;
    }

    /// 🔥 PHOTO REQUIRED

    if (photoFile == null ||
        !['jpg', 'jpeg', 'png'].contains(photoFile!.extension!.toLowerCase())) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Upload valid Photo")));

      return;
    }

    /// 🔥 PAN OPTIONAL
    if (panFile != null &&
        !checkFileName(panFile, ['pan'], ['pdf', 'jpg', 'jpeg', 'png'])) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Upload valid PAN")));

      return;
    }

    /// 🔥 RESUME OPTIONAL
    if (resumeFile != null &&
        !checkFileName(resumeFile, ['resume', 'cv'], ['pdf', 'doc', 'docx'])) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Upload valid Resume")));

      return;
    }

    try {
      var request = http.MultipartRequest(
        "POST",

        Uri.parse("$baseUrl/add_employee"),
      );

      /// TEXT DATA
      request.fields["name"] = name.text.trim();

      request.fields["email"] = email.text.trim();

      request.fields["phone"] = phone.text.trim();

      request.fields["address"] = address.text.trim();

      request.fields["salary"] = salary.text.trim();

      request.fields["joining_date"] = joiningDate.text.trim();

      request.fields["department"] = department;

      request.fields["designation"] = designation;

      String finalDutyTime = dutyTime;

      if (dutyTime == "Other" && customStart != null && customEnd != null) {
        finalDutyTime =
            "Other (${customStart!.format(context)}-${customEnd!.format(context)})";
      }

      request.fields["duty_time"] = finalDutyTime;

      request.fields["required_hours"] = requiredHours.toString();

      /// FILES

      if (aadharFile != null && aadharFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'aadhar',

            aadharFile!.bytes!,

            filename: aadharFile!.name,

            contentType: MediaType('application', 'octet-stream'),
          ),
        );
      }

      if (panFile != null && panFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'pan',

            panFile!.bytes!,

            filename: panFile!.name,

            contentType: MediaType('application', 'octet-stream'),
          ),
        );
      }

      if (resumeFile != null && resumeFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'resume',

            resumeFile!.bytes!,

            filename: resumeFile!.name,

            contentType: MediaType('application', 'octet-stream'),
          ),
        );
      }

      if (photoFile != null && photoFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'photo',

            photoFile!.bytes!,

            filename: photoFile!.name,

            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }
      final response = await request.send();

      final responseData = await response.stream.bytesToString();

      final data = jsonDecode(responseData);

      if (response.statusCode == 200) {
        String empId = data["employee_id"];

        String password = data["password"];

        showDialog(
          context: context,

          builder:
              (_) => AlertDialog(
                title: const Text("Employee Created"),

                content: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [Text("ID: $empId"), Text("Password: $password")],
                ),

                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    child: const Text("OK"),
                  ),
                ],
              ),
        );

        /// CLEAR FORM

        name.clear();

        email.clear();

        phone.clear();

        address.clear();

        salary.clear();

        joiningDate.clear();

        setState(() {
          aadharFile = null;

          panFile = null;

          resumeFile = null;

          photoFile = null;
        });
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(data["message"])));
      }
    } catch (e) {
      print(e);
    }
  }

  /// 🔥 FIELD
  Widget buildField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: TextFormField(
        controller: controller,
        maxLength: label == "Phone" ? 10 : null,

        keyboardType:
            label == "Phone"
                ? TextInputType.number
                : label == "Salary"
                ? TextInputType.number
                : TextInputType.text,

        inputFormatters:
            label == "Name"
                ? [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]'))]
                : label == "Phone"
                ? [FilteringTextInputFormatter.digitsOnly]
                : label == "Salary"
                ? [FilteringTextInputFormatter.digitsOnly]
                : null,
        validator: (val) {
          if (val == null || val.trim().isEmpty) {
            return "$label is required";
          }

          /// 🔥 NAME VALIDATION
          if (label == "Name") {
            RegExp nameRegex = RegExp(r'^[a-zA-Z ]+$');

            if (!nameRegex.hasMatch(val)) {
              return "Enter valid name";
            }
          }

          /// 🔥 EMAIL VALIDATION
          if (label == "Email") {
            RegExp emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$');

            if (!emailRegex.hasMatch(val)) {
              return "Enter valid Gmail";
            }
          }

          /// 🔥 PHONE VALIDATION
          if (label == "Phone") {
            if (val.length != 10) {
              return "Phone must be 10 digits";
            }
          }

          return null;
        },

        decoration: InputDecoration(
          labelText: label,

          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget buildDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: DropdownButtonFormField<String>(
        initialValue: value,

        items:
            items
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),

        onChanged: onChanged,

        decoration: InputDecoration(
          labelText: label,

          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget uploadTile(String title, PlatformFile? file, String type) {
    return ListTile(
      title: Text(title),

      subtitle: Text(file?.name ?? "No file selected"),

      trailing: IconButton(
        icon: const Icon(Icons.upload_file),

        onPressed: () => pickFile(type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },

      child: Scaffold(
        appBar: AppBar(
          title: const Text("Add Employee"),

          backgroundColor: Colors.deepPurple,
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),

              child: Form(
                key: _formKey,

                child: Column(
                  children: [
                    buildField(name, "Name"),

                    buildField(email, "Email"),

                    buildField(phone, "Phone"),

                    buildField(address, "Address"),

                    buildField(salary, "Salary"),
                    GestureDetector(
                      onTap: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null) {
                          joiningDate.text = picked.toString().split(" ")[0];

                          setState(() {});
                        }
                      },

                      child: AbsorbPointer(
                        child: buildField(joiningDate, "Joining Date"),
                      ),
                    ),

                    buildDropdown("Department", department, [
                      "OT",
                      "Reception",
                      "Account",
                      "Nursing",
                      "Housekeeping",
                      "Other",
                    ], (v) => setState(() => department = v!)),

                    buildDropdown(
                      "Designation",

                      designation,

                      [
                        "OT Assistant",
                        "Receptionist",
                        "Accountant",
                        "X-Ray Technician",
                        "RMO",
                        "Other",
                      ],

                      (v) => setState(() => designation = v!),
                    ),

                    // 🔥 NEW DUTY DROPDOWN
                    buildDropdown("Duty Time", dutyTime, [
                      "General Duty (9AM-5PM)",

                      "Staff Duty 1 (8AM-3PM)",

                      "Staff Duty 2 (3PM-10PM)",

                      "RMO Duty (10PM-8AM)",

                      "Reception Duty 1 (10AM-3PM)",

                      "Reception Duty 2 (3PM-10PM)",
                      "Other",
                    ], (v) => updateDuty(v!)),

                    // 🔥 REQUIRED HOURS
                    Container(
                      width: double.infinity,

                      padding: const EdgeInsets.all(14),

                      margin: const EdgeInsets.only(bottom: 12),

                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade50,

                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: Text(
                        "Required Hours: $requiredHours hrs",

                        style: const TextStyle(
                          fontSize: 16,

                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    if (dutyTime == "Other")
                      Column(
                        children: [
                          ListTile(
                            title: Text(
                              customStart == null
                                  ? "Select Start Time"
                                  : customStart!.format(context),
                            ),

                            trailing: Icon(Icons.access_time),

                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,

                                initialTime: TimeOfDay.now(),
                              );

                              if (picked != null) {
                                customStart = picked;

                                calculateHours();
                              }
                            },
                          ),

                          ListTile(
                            title: Text(
                              customEnd == null
                                  ? "Select End Time"
                                  : customEnd!.format(context),
                            ),

                            trailing: Icon(Icons.access_time),

                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,

                                initialTime: TimeOfDay.now(),
                              );

                              if (picked != null) {
                                customEnd = picked;

                                calculateHours();
                              }
                            },
                          ),
                        ],
                      ),

                    const SizedBox(height: 10),

                    /// DOCUMENTS
                    uploadTile("Aadhar", aadharFile, "aadhar"),

                    uploadTile("PAN", panFile, "pan"),

                    uploadTile("Resume", resumeFile, "resume"),

                    uploadTile("Photo", photoFile, "photo"),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                        onPressed: saveEmployee,

                        child: const Text("Save Employee"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
