class Employee {

  int id;

  String name;

  String email;

  String phone;

  String address;

  String employeeId;

  String password;

  double salary;

  String department;

  String designation;

  String dutyTime;

  double requiredHours;

  String joiningDate;

  int leaves;

  int overtimeHours;

  int totalWorkingDays;

  int presentDays;

  String? aadhar;

  String? pan;

  String? resume;

  String? photo;

  String get photoUrl {

  if (photo == null ||
      photo!.isEmpty) {

    return "";
  }

  return
  "http://127.0.0.1:5000/uploads/$photo";
}

  Employee({

    required this.id,

    required this.name,

    required this.email,

    required this.phone,

    required this.address,

    required this.employeeId,

    required this.password,

    required this.salary,

    required this.department,

    required this.designation,

    required this.dutyTime,

    required this.requiredHours,

    required this.joiningDate,

    this.leaves = 0,

    this.overtimeHours = 0,

    this.totalWorkingDays = 30,

    this.presentDays = 0,

    this.aadhar,

    this.pan,

    this.resume,

    this.photo,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {

    return Employee(

      id: json["id"],

      name: json["name"] ?? "",

      email: json["email"] ?? "",

      phone: json["phone"] ?? "",

      address: json["address"] ?? "",

      employeeId: json["employee_id"] ?? "",

      password: json["password"] ?? "",

      salary: (json["salary"] ?? 0).toDouble(),

      department: json["department"] ?? "",

      designation: json["designation"] ?? "",

      dutyTime: json["duty_time"] ?? "",

      requiredHours:
          (json["required_hours"] ?? 0).toDouble(),

      joiningDate: json["joining_date"] ?? "",

      aadhar: json["aadhar"],

      pan: json["pan"],

      resume: json["resume"],

      photo: json["photo"],
    );
  }
}