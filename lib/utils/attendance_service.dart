import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/attendance_model.dart';

class AttendanceService {
  static List<AttendanceModel> records = [];

  // 🔥 LOAD DATA (app start pe)
  static Future<void> load() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? data = prefs.getString("attendance");

    if (data != null) {
      List list = jsonDecode(data);

      records = list.map((e) => AttendanceModel.fromJson(e)).toList();
    }
  }

  // 🔥 SAVE DATA
  static Future<void> save() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String data = jsonEncode(records.map((e) => e.toJson()).toList());

    await prefs.setString("attendance", data);
  }

  // 🔥 ADD RECORD
  static Future<void> add(AttendanceModel record) async {
    records.insert(0, record);
    await save();
  }
}