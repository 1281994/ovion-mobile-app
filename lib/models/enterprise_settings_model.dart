class EnterpriseSettings {
  final int startOfWeek;
  final int endOfWeek;
  final double restDayPayPercentage;
  final double overtimePayPercentage;
  final double lunchTime;

  EnterpriseSettings({
    required this.startOfWeek,
    required this.endOfWeek,
    required this.restDayPayPercentage,
    required this.overtimePayPercentage,
    required this.lunchTime,
  });

  factory EnterpriseSettings.fromJson(Map<String, dynamic> json) {
    return EnterpriseSettings(
      startOfWeek: json['startOfWeek'] ?? 0,
      endOfWeek: json['endOfWeek'] ?? 0,
      restDayPayPercentage: (json['restDayPayPercentage'] ?? 0).toDouble(),
      overtimePayPercentage: (json['overtimePayPercentage'] ?? 0).toDouble(),
      lunchTime: (json['lunchTime'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startOfWeek': startOfWeek,
      'endOfWeek': endOfWeek,
      'restDayPayPercentage': restDayPayPercentage,
      'overtimePayPercentage': overtimePayPercentage,
      'lunchTime': lunchTime,
    };
  }
}
