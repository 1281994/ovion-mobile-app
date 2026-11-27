class SupervisorEmployee {
  final String userId;
  final String hireId;
  final String applicationId;
  final String projectMemberId;
  final String workerName;
  final String role;
  final String? contractStart;
  final String? contractEnd;
  final double workedHours;
  final double weeklyHours;
  final EmployeeFeedback feedback;
  final String changeReason;
  final int status;

  SupervisorEmployee({
    required this.userId,
    required this.hireId,
    required this.applicationId,
    required this.projectMemberId,
    required this.workerName,
    required this.role,
    this.contractStart,
    this.contractEnd,
    required this.workedHours,
    required this.weeklyHours,
    required this.feedback,
    required this.changeReason,
    required this.status,
  });

  factory SupervisorEmployee.fromJson(Map<String, dynamic> json) {
    return SupervisorEmployee(
      userId: json['userId'] ?? '',
      hireId: json['hireId'] ?? '',
      applicationId: json['applicationId'] ?? '',
      projectMemberId: json['projectMemberId'] ?? '',
      workerName: json['workerName'] ?? '',
      role: json['role'] ?? '',
      contractStart: json['contractStart'],
      contractEnd: json['contractEnd'],
      workedHours: (json['workedHours'] is int)
          ? (json['workedHours'] as int).toDouble()
          : (json['workedHours'] ?? 0.0),
      weeklyHours: (json['weeklyHours'] is int)
          ? (json['weeklyHours'] as int).toDouble()
          : (json['weeklyHours'] ?? 0.0),
      feedback: EmployeeFeedback.fromJson(json['feedback'] ?? {}),
      changeReason: json['changeReason'] ?? '',
      status: json['status'] ?? 0,
    );
  }
}

class EmployeeFeedback {
  final String feedbackId;
  final int rating;
  final String comment;

  EmployeeFeedback({
    required this.feedbackId,
    required this.rating,
    required this.comment,
  });

  factory EmployeeFeedback.fromJson(Map<String, dynamic> json) {
    return EmployeeFeedback(
      feedbackId: json['feedbackId'] ?? '',
      rating: json['rating'] ?? 0,
      comment: json['comment'] ?? '',
    );
  }
}
