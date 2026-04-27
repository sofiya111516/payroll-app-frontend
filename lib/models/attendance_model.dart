class AttendanceModel {
  String date;
  String login;
  String logout;
  String hours;
  String ot;
  String salary;

  AttendanceModel({
    required this.date,
    required this.login,
    required this.logout,
    required this.hours,
    required this.ot,
    required this.salary,
  });

  // 🔥 TO JSON
  Map<String, dynamic> toJson() {
    return {
      "date": date,
      "login": login,
      "logout": logout,
      "hours": hours,
      "ot": ot,
      "salary": salary,
    };
  }

  // 🔥 FROM JSON
  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      date: json["date"],
      login: json["login"],
      logout: json["logout"],
      hours: json["hours"],
      ot: json["ot"],
      salary: json["salary"],
    );
  }
}