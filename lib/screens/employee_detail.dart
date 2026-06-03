import 'package:flutter/material.dart';
import '../employee.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

class EmployeeDetail extends StatefulWidget {
  final Employee emp;

  const EmployeeDetail({super.key, required this.emp});

  @override
  State<EmployeeDetail> createState() => _EmployeeDetailState();
}

class _EmployeeDetailState extends State<EmployeeDetail> {
  /// 🔥 FILE PICK (NOW SAVES PATH)
  Future<void> pickFile(String type) async {
    final result = await FilePicker.platform.pickFiles(withData: true);

    if (result != null) {
      PlatformFile file = result.files.single;

      await updateDocument(type, file);
    }
  }

  Future<void> updateDocument(String type, PlatformFile file) async {
    var request = http.MultipartRequest(
      'PUT',

      Uri.parse("http://localhost:5000/update_employee/${widget.emp.id}"),
    );

    request.files.add(
      http.MultipartFile.fromBytes(type, file.bytes!, filename: file.name),
    );

    final response = await request.send();

    if (response.statusCode == 200) {
      setState(() {
        if (type == "aadhar") {
          widget.emp.aadhar = file.name;
        }

        if (type == "pan") {
          widget.emp.pan = file.name;
        }

        if (type == "resume") {
          widget.emp.resume = file.name;
        }

        if (type == "photo") {
          widget.emp.photo = file.name;
        }
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Document Updated")));
    }
  }

  Future<void> updateEmployee() async {
    var request = http.MultipartRequest(
      'PUT',

      Uri.parse("http://localhost:5000/update_employee/${widget.emp.id}"),
    );

    /// TEXT DATA
    request.fields['name'] = widget.emp.name;

    request.fields['email'] = widget.emp.email;

    request.fields['phone'] = widget.emp.phone;

    request.fields['address'] = widget.emp.address;

    request.fields['department'] = widget.emp.department;

    request.fields['designation'] = widget.emp.designation;

    request.fields['salary'] = widget.emp.salary.toString();

    request.fields['duty_time'] = widget.emp.dutyTime;

    request.fields['required_hours'] = widget.emp.requiredHours.toString();

    request.fields['joining_date'] = widget.emp.joiningDate;

    /// AADHAR
    if (widget.emp.aadhar != null && widget.emp.aadhar!.contains(":")) {
      request.files.add(
        await http.MultipartFile.fromPath('aadhar', widget.emp.aadhar!),
      );
    }

    /// PAN
    if (widget.emp.pan != null && widget.emp.pan!.contains(":")) {
      request.files.add(
        await http.MultipartFile.fromPath('pan', widget.emp.pan!),
      );
    }

    /// RESUME
    if (widget.emp.resume != null && widget.emp.resume!.contains(":")) {
      request.files.add(
        await http.MultipartFile.fromPath('resume', widget.emp.resume!),
      );
    }

    /// PHOTO
    if (widget.emp.photo != null && widget.emp.photo!.contains(":")) {
      request.files.add(
        await http.MultipartFile.fromPath('photo', widget.emp.photo!),
      );
    }

    final response = await request.send();

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Employee Updated Successfully")),
      );

      setState(() {});
    }
  }

  /// 🔥 FIELD
  Widget field(String label, String value, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: TextEditingController(text: value),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  /// 🔥 DOCUMENT UI (SHOW NAME FROM PATH)
  Widget docUpload(String title, String? file, String type) {
    String fileName =
        file != null && file.isNotEmpty
            ? file.split('/').last
            : "No file selected";

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xfff1edf7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.insert_drive_file, color: Colors.deepPurple),
          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(fileName, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// VIEW
              ElevatedButton(
                onPressed: () async {
                  if (file != null && file.isNotEmpty) {
                    await launchUrl(
                      Uri.parse("http://localhost:5000/uploads/$file"),
                    );
                  }
                },

                child: const Text("View"),
              ),

              const SizedBox(width: 8),

              /// EDIT
              ElevatedButton(
                onPressed: () async {
                  await pickFile(type);

                  setState(() {});
                },

                child: const Text("Edit"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    bool isMobile = width < 600;

    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),

      appBar: AppBar(
        title: const Text("Employee Detail"),
        backgroundColor: Colors.deepPurple,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 10 : 20),

        child: Center(
          child: SizedBox(
            width: isMobile ? double.infinity : 650,

            child: Column(
              children: [
                /// HEADER
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xff6a11cb), Color(0xff2575fc)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,

                        backgroundColor: Colors.white,

                        backgroundImage:
                            widget.emp.photoUrl.isNotEmpty
                                ? NetworkImage(widget.emp.photoUrl)
                                : null,

                        child:
                            widget.emp.photoUrl.isEmpty
                                ? Text(widget.emp.name[0].toUpperCase())
                                : null,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          widget.emp.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// DETAILS
                /// DETAILS
                field("Name", widget.emp.name, (v) => widget.emp.name = v),

                field("Email", widget.emp.email, (v) => widget.emp.email = v),

                field("Phone", widget.emp.phone, (v) => widget.emp.phone = v),

                field(
                  "Address",
                  widget.emp.address,
                  (v) => widget.emp.address = v,
                ),

                field(
                  "Department",
                  widget.emp.department,
                  (v) => widget.emp.department = v,
                ),

                field(
                  "Designation",
                  widget.emp.designation,
                  (v) => widget.emp.designation = v,
                ),

                field(
                  "Employee ID",
                  widget.emp.employeeId,
                  (v) => widget.emp.employeeId = v,
                ),

                field(
                  "Password",
                  widget.emp.password,
                  (v) => widget.emp.password = v,
                ),

                field(
                  "Joining Date",
                  widget.emp.joiningDate,
                  (v) => widget.emp.joiningDate = v,
                ),

                field(
                  "Duty Time",
                  widget.emp.dutyTime,
                  (v) => widget.emp.dutyTime = v,
                ),

                field(
                  "Required Hours",
                  widget.emp.requiredHours.toString(),
                  (v) => widget.emp.requiredHours = double.tryParse(v) ?? 0,
                ),

                field(
                  "Salary",
                  widget.emp.salary.toString(),
                  (v) => widget.emp.salary = double.tryParse(v) ?? 0,
                ),

                const SizedBox(height: 10),

                /// 🔥 DOCUMENTS
                docUpload("Aadhar", widget.emp.aadhar, "aadhar"),

                docUpload("PAN", widget.emp.pan, "pan"),

                docUpload("Resume", widget.emp.resume, "resume"),

                docUpload("Photo", widget.emp.photo, "photo"),
                const SizedBox(height: 20),

                /// SAVE
                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton(
                    onPressed: () async {
                      await updateEmployee();
                    },

                    child: const Text("Save Changes"),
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
