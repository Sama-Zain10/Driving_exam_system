
class NotificationModel {
  final String notificationId;
  final String examId;
  final String examTitle;
  final String title;
  final String message;
  final bool isRead;
  final DateTime? createdAt;
  final DateTime? readAt;
  final String type;

  const NotificationModel({
    required this.notificationId,
    required this.examId,
    required this.examTitle,
    required this.title,
    required this.message,
    required this.isRead,
    this.createdAt,
    this.readAt,
    this.type = "",
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId: json['notificationId']?.toString() ?? '',
      examId: json['examId']?.toString() ?? '',
      examTitle: json['examTitle']?.toString() ?? '',
      title: json['title']?.toString() ?? 'New Notification',
      message: json['message']?.toString() ?? '',
      isRead: json['isRead'] == true,
      createdAt: _parseDate(json['createdAt']),
      readAt: _parseDate(json['readAt']),
      type: json['type']?.toString() ?? '',
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    if (value is DateTime) return value;

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }

  NotificationModel copyWith({
    bool? isRead,
    DateTime? readAt,
  }) {
    return NotificationModel(
      notificationId: notificationId,
      examId: examId,
      examTitle: examTitle,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
      type: type,
    );
  }
}
