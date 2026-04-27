import '../models/notification_model.dart';

class NotificationService {
  static List<NotificationModel> notifications = [];

  static List<String> approvedLeaves = [];

  // ADD
  static void add(String title, String time, {String? id}) {
    notifications.insert(
      0,
      NotificationModel(
        title: title,
        time: time,
        id: id,
      ),
    );
  }

  // REMOVE
  static void removeById(String id) {
    notifications.removeWhere((n) => n.id == id);
  }

  // 🔥 APPROVED LEAVE COUNT
  static int getApprovedLeavesCount() {
    return approvedLeaves.length;
  }

  // 🔥 ADD APPROVED LEAVE
  static void approveLeave(String id) {
    approvedLeaves.add(id);
  }

  // 🔥 REMOVE APPROVED (on delete)
  static void removeApprovedLeave(String id) {
    approvedLeaves.remove(id);
  }
}