import 'package:flutter/material.dart';
import '../utils/notification_service.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = NotificationService.notifications;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: Text("Notifications"),
        backgroundColor: Colors.deepPurple,
      ),

      body: data.isEmpty
          ? Center(child: Text("No Notifications Yet"))
          : ListView.builder(
              padding: EdgeInsets.symmetric(vertical: 10),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final n = data[index];

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 380), // 🔥 width control

                    child: Container(
                      margin: EdgeInsets.only(bottom: 10),
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8), // 🔥 compact height

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),

                        // 🔥 input field jaisa border
                        border: Border.all(color: Colors.grey.shade400),
                      ),

                      child: Row(
                        children: [

                          // 🔔 SMALL ICON
                          Container(
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.notifications,
                              size: 16, // 🔥 small icon
                              color: Colors.deepPurple,
                            ),
                          ),

                          SizedBox(width: 8),

                          // 📄 TEXT
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  n.title,
                                  style: TextStyle(
                                    fontSize: 13, // 🔥 compact text
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  n.time,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}