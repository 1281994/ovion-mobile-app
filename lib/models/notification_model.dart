class NotificationModel {
  final String id;
  final String keyWord;
  final String location;
  final String? workAvailability;
  final String? jobCategory;
  final int status;
  final String createdAt;

  NotificationModel({
    required this.id,
    required this.keyWord,
    required this.location,
    this.workAvailability,
    this.jobCategory,
    required this.status,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      keyWord: json['keyWord'] ?? '',
      location: json['location'] ?? '',
      workAvailability: json['workAvailability'],
      jobCategory: json['jobCategory'],
      status: json['status'] ?? 0,
      createdAt: json['createdAt'] ?? '',
    );
  }
  NotificationModel copyWith({
    String? id,
    String? keyWord,
    String? location,
    String? workAvailability,
    String? jobCategory,
    int? status,
    String? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      keyWord: keyWord ?? this.keyWord,
      location: location ?? this.location,
      workAvailability: workAvailability ?? this.workAvailability,
      jobCategory: jobCategory ?? this.jobCategory,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
