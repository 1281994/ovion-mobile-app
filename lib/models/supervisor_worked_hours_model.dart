class WorkedHoursResponse {
  final double totalWeeklyRegular;
  final double totalWeeklyOvertime;
  final double totalWeeklyDriving;
  final WorkedHoursData workedHours;

  WorkedHoursResponse({
    required this.totalWeeklyRegular,
    required this.totalWeeklyOvertime,
    required this.totalWeeklyDriving,
    required this.workedHours,
  });

  factory WorkedHoursResponse.fromJson(Map<String, dynamic> json) {
    return WorkedHoursResponse(
      totalWeeklyRegular:
          (json['totalWeeklyRegular'] as num?)?.toDouble() ?? 0.0,
      totalWeeklyOvertime:
          (json['totalWeeklyOvertime'] as num?)?.toDouble() ?? 0.0,
      totalWeeklyDriving:
          (json['totalWeeklyDriving'] as num?)?.toDouble() ?? 0.0,
      workedHours: WorkedHoursData.fromJson(json['workedHours'] ?? {}),
    );
  }
}

class WorkedHoursData {
  final List<WorkedHourItem> data;
  final int totalRecords;
  final int totalPages;
  final int pageNumber;
  final int pageSize;

  WorkedHoursData({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.pageNumber,
    required this.pageSize,
  });

  factory WorkedHoursData.fromJson(Map<String, dynamic> json) {
    try {
      final list = (json['data'] as List<dynamic>?) ?? [];
      final parsedList = <WorkedHourItem>[];

      for (var item in list) {
        try {
          parsedList.add(WorkedHourItem.fromJson(item));
        } catch (e) {
          // print('Error parsing WorkedHourItem: $e \nItem: $item');
        }
      }

      return WorkedHoursData(
        data: parsedList,
        totalRecords: json['totalRecords'] ?? 0,
        totalPages: json['totalPages'] ?? 0,
        pageNumber: json['pageNumber'] ?? 1,
        pageSize: json['pageSize'] ?? 10,
      );
    } catch (e) {
      // print('Error parsing WorkedHoursData: $e');
      return WorkedHoursData(
        data: [],
        totalRecords: 0,
        totalPages: 0,
        pageNumber: 1,
        pageSize: 10,
      );
    }
  }
}

class WorkedHourItem {
  final String hourId;
  final DateTime workingDate;
  final String startTime;
  final String endTime;
  final double totalHours;
  final int? lunchTime; // Minutes presumably
  final int type; // 1: Regular, 2: Overtime, 3: Driving
  final bool isActive;

  WorkedHourItem({
    required this.hourId,
    required this.workingDate,
    required this.startTime,
    required this.endTime,
    required this.totalHours,
    this.lunchTime,
    required this.type,
    required this.isActive,
  });

  factory WorkedHourItem.fromJson(Map<String, dynamic> json) {
    return WorkedHourItem(
      hourId: json['hourId'] ?? '',
      workingDate:
          DateTime.tryParse(json['workingDate']?.toString() ?? '') ??
          DateTime.now(),
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0.0,
      lunchTime: (json['lunchTime'] as num?)?.toInt(),
      type: json['type'] ?? 1,
      isActive: json['isActive'] ?? true,
    );
  }

  String get typeName {
    switch (type) {
      case 1:
        return 'Regular';
      case 2:
        return 'Overtime';
      case 3:
        return 'Driving';
      default:
        return 'Unknown';
    }
  }
}
