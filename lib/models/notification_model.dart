class NotificationModel {
  String title;
  String time;
  String? id;

  NotificationModel({
    required this.title,
    required this.time,
    this.id,
  });
}