class NotificationPayload {
  final String title;
  final String message;
  final String type;
  final String reference;

  NotificationPayload({
    required this.title,
    required this.message,
    required this.type,
    required this.reference,
  });

  factory NotificationPayload.fromJson(Map<String, dynamic> json) {
    return NotificationPayload(
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      reference: json['reference']?.toString() ?? '',
    );
  }
}

class NotificationDetails {
  final String title;
  final String location;
  final String category;
  final String updatedAt;

  NotificationDetails({
    required this.title, 
    required this.location, 
    required this.category, 
    required this.updatedAt
  });

  factory NotificationDetails.fromJson(Map<String, dynamic> json) {
    String dateStr = '';
    if (json['metaData'] != null && json['metaData']['date'] != null) {
       dateStr = json['metaData']['date']['updateAt']?.toString() ?? '';
    }
    return NotificationDetails(
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      category: json['category'] ?? '',
      updatedAt: dateStr,
    );
  }
}

class SystemNotification {
  final String id;
  final NotificationPayload payload;
  bool isRead;
  final String createdAt;
  NotificationDetails? details;

  SystemNotification({
    required this.id,
    required this.payload,
    required this.isRead,
    required this.createdAt,
    this.details,
  });

  factory SystemNotification.fromJson(Map<String, dynamic> json) {
    return SystemNotification(
      id: json['id'] ?? '',
      payload: json['payload'] != null 
          ? NotificationPayload.fromJson(json['payload']) 
          : NotificationPayload(title: 'No Title', message: 'No Message', type: '', reference: ''),
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] ?? '',
    );
  }
}
