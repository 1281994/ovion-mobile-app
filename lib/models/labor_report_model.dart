class LaborReportResponse {
  final int groupMode;
  final List<LaborReportEnterprise> enterprises;
  final double totalRegular;
  final double totalOvertime;
  final double totalHours;
  final double totalPerDiem;
  final String startDate;
  final String endDate;

  LaborReportResponse({
    required this.groupMode,
    required this.enterprises,
    required this.totalRegular,
    required this.totalOvertime,
    required this.totalHours,
    required this.totalPerDiem,
    required this.startDate,
    required this.endDate,
  });

  factory LaborReportResponse.fromJson(Map<String, dynamic> json) {
    return LaborReportResponse(
      groupMode: json['groupMode'] ?? 0,
      enterprises: (json['enterprises'] as List?)
              ?.map((e) => LaborReportEnterprise.fromJson(e))
              .toList() ??
          [],
      totalRegular: (json['totalRegular'] as num?)?.toDouble() ?? 0.0,
      totalOvertime: (json['totalOvertime'] as num?)?.toDouble() ?? 0.0,
      totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0.0,
      totalPerDiem: (json['totalPerDiem'] as num?)?.toDouble() ?? 0.0,
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
    );
  }
}

class LaborReportEnterprise {
  final String enterpriseName;
  final List<LaborReportVacancy> vacancies;
  final double totalRegular;
  final double totalOvertime;
  final double totalHours;
  final double totalPerDiem;

  LaborReportEnterprise({
    required this.enterpriseName,
    required this.vacancies,
    required this.totalRegular,
    required this.totalOvertime,
    required this.totalHours,
    required this.totalPerDiem,
  });

  factory LaborReportEnterprise.fromJson(Map<String, dynamic> json) {
    return LaborReportEnterprise(
      enterpriseName: json['enterpriseName'] ?? '',
      vacancies: (json['vacancies'] as List?)
              ?.map((v) => LaborReportVacancy.fromJson(v))
              .toList() ??
          [],
      totalRegular: (json['totalRegular'] as num?)?.toDouble() ?? 0.0,
      totalOvertime: (json['totalOvertime'] as num?)?.toDouble() ?? 0.0,
      totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0.0,
      totalPerDiem: (json['totalPerDiem'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LaborReportVacancy {
  final int projectId;
  final String projectName;
  final List<LaborReportWorker> workers;
  final double totalRegular;
  final double totalOvertime;
  final double totalHours;
  final double totalPerDiem;

  LaborReportVacancy({
    required this.projectId,
    required this.projectName,
    required this.workers,
    required this.totalRegular,
    required this.totalOvertime,
    required this.totalHours,
    required this.totalPerDiem,
  });

  factory LaborReportVacancy.fromJson(Map<String, dynamic> json) {
    return LaborReportVacancy(
      projectId: json['projectId'] ?? 0,
      projectName: json['projectName'] ?? '',
      workers: (json['workers'] as List?)
              ?.map((w) => LaborReportWorker.fromJson(w))
              .toList() ??
          [],
      totalRegular: (json['totalRegular'] as num?)?.toDouble() ?? 0.0,
      totalOvertime: (json['totalOvertime'] as num?)?.toDouble() ?? 0.0,
      totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0.0,
      totalPerDiem: (json['totalPerDiem'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LaborReportWorker {
  final int hireId;
  final int workerId;
  final String userName;
  final double hours; // Regular hours
  final double overtimeHours;
  final double perDiem;
  final double totalHours;
  final String workedDateStart;
  final String workedDateEnd;

  LaborReportWorker({
    required this.hireId,
    required this.workerId,
    required this.userName,
    required this.hours,
    required this.overtimeHours,
    required this.perDiem,
    required this.totalHours,
    required this.workedDateStart,
    required this.workedDateEnd,
  });


  factory LaborReportWorker.fromJson(Map<String, dynamic> json) {
    return LaborReportWorker(
      hireId: json['hireId'] ?? 0,
      workerId: json['workerId'] ?? 0,
      userName: json['userName'] ?? '',
      hours: (json['hours'] as num?)?.toDouble() ?? 0.0,
      overtimeHours: (json['overtimeHours'] as num?)?.toDouble() ?? 0.0,
      perDiem: (json['perDiem'] as num?)?.toDouble() ?? 0.0,
      totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0.0,
      workedDateStart: json['workedDateStart'] ?? '',
      workedDateEnd: json['workedDateEnd'] ?? '',
    );
  }
}

/// Helper model for Client Work Report Screen (Flat structure)
class LaborReportItem {
  final String enterprise;
  final String worker;
  final String job;
  final String startDate;
  final String endDate;
  final double regularHours;
  final double overtimeHours;
  final double perDiem;

  LaborReportItem({
    required this.enterprise,
    required this.worker,
    required this.job,
    required this.startDate,
    required this.endDate,
    required this.regularHours,
    required this.overtimeHours,
    required this.perDiem,
  });

  // Keep fromJson for backward compatibility if needed, though we will likely map manually in service
  factory LaborReportItem.fromJson(Map<String, dynamic> json) {
    return LaborReportItem(
      enterprise: json['enterprise'] ?? '',
      worker: json['worker'] ?? '',
      job: json['job'] ?? '',
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      regularHours: (json['regularHours'] as num?)?.toDouble() ?? 0.0,
      overtimeHours: (json['overtimeHours'] as num?)?.toDouble() ?? 0.0,
      perDiem: (json['perDiem'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
