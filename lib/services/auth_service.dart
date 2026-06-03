import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class AuthService {

  static Future<Map<String, dynamic>> login(
      String employeeId,
      String password
      ) async {

    final response = await http.post(
      Uri.parse("${ApiService.baseUrl}/login"),

      headers: {
        "Content-Type": "application/json"
      },

      body: jsonEncode({
        "employee_id": employeeId,
        "password": password
      }),
    );

    return jsonDecode(response.body);
  }
}