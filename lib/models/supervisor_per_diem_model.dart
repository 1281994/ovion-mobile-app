class PerDiemResponse {
  final double totalWeekly;
  final PerDiemsData perDiems;

  PerDiemResponse({required this.totalWeekly, required this.perDiems});

  factory PerDiemResponse.fromJson(Map<String, dynamic> json) {
    return PerDiemResponse(
      totalWeekly: (json['totalWeekly'] is int) 
          ? (json['totalWeekly'] as int).toDouble() 
          : (json['totalWeekly'] ?? 0.0),
      perDiems: PerDiemsData.fromJson(json['perDiems'] ?? {}),
    );
  }
}

class PerDiemsData {
  final List<PerDiemItem> data;
  final int totalRecords;

  PerDiemsData({required this.data, required this.totalRecords});

  factory PerDiemsData.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    List<PerDiemItem> dataList = list.map((i) => PerDiemItem.fromJson(i)).toList();
    
    return PerDiemsData(
      data: dataList,
      totalRecords: json['totalRecords'] ?? 0,
    );
  }
}

class PerDiemItem {
  final String perDiemId;
  final DateTime date;
  final double totalAmount;
  final String comment;
  final String createdByUser;
  final int statusId;
  final bool isActive;

  PerDiemItem({
    required this.perDiemId,
    required this.date,
    required this.totalAmount,
    required this.comment,
    required this.createdByUser,
    required this.statusId,
    required this.isActive,
  });

  factory PerDiemItem.fromJson(Map<String, dynamic> json) {
    return PerDiemItem(
      perDiemId: json['perDiemId'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      totalAmount: (json['totalAmount'] is int) 
          ? (json['totalAmount'] as int).toDouble() 
          : (json['totalAmount'] ?? 0.0),
      comment: json['comment'] ?? '',
      createdByUser: json['createdByUser'] ?? '',
      statusId: json['statusId'] ?? 0,
      isActive: json['isActive'] ?? false,
    );
  }
}
