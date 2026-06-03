import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List notifications = [];

  bool isLoading = true;

  final String baseUrl = "http://127.0.0.1:5000";

  @override
  void initState() {
    super.initState();

    fetchNotifications();
  }

  // ================= FETCH =================
  Future<void> fetchNotifications() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      int userId = prefs.getInt("user_id") ?? 0;

      print("USER ID = $userId");

      final response = await http.get(
        Uri.parse("$baseUrl/notifications/$userId"),
      );

      print(response.statusCode);

      print(response.body);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        setState(() {
          notifications = data;

          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print("ERROR = $e");

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Notifications"),

        backgroundColor: Colors.deepPurple,
      ),

      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : notifications.isEmpty
              ? const Center(
                child: Text("No Notifications", style: TextStyle(fontSize: 18)),
              )
              : RefreshIndicator(
                onRefresh: fetchNotifications,

                child: ListView.builder(
                  padding: const EdgeInsets.all(12),

                  itemCount: notifications.length,

                  itemBuilder: (context, index) {
                    final n = notifications[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),

                      padding: const EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(color: Colors.grey.shade300),

                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,

                            blurRadius: 4,

                            offset: Offset(0, 2),
                          ),
                        ],
                      ),

                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // 🔔 ICON
                          Container(
                            padding: const EdgeInsets.all(8),

                            decoration: BoxDecoration(
                              color: Colors.deepPurple.withOpacity(0.1),

                              shape: BoxShape.circle,
                            ),

                            child: const Icon(
                              Icons.notifications,

                              color: Colors.deepPurple,

                              size: 20,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // 📄 MESSAGE
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  n["message"]?.toString() ?? "",

                                  style: const TextStyle(
                                    fontSize: 14,

                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  n["created_at"] == null ||
                                          n["created_at"] == "None"
                                      ? "Just now"
                                      : n["created_at"].toString(),

                                  style: const TextStyle(
                                    fontSize: 11,

                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
    );
  }
}
