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
      feedbackId: json['feedbackId']?.toString() ?? '',
      rating: json['rating'] is int ? json['rating'] : 0,
      comment: json['comment']?.toString() ?? '',
    );
  }
}

class ClientVacancyEmployee {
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
  final String? changeReason;
  final int status;
  final EmployeeFeedback? feedback;

  ClientVacancyEmployee({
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
    this.changeReason,
    required this.status,
    this.feedback,
  });

  factory ClientVacancyEmployee.fromJson(Map<String, dynamic> json) {
    return ClientVacancyEmployee(
      userId: json['userId']?.toString() ?? '',
      hireId: json['hireId']?.toString() ?? '',
      applicationId: json['applicationId']?.toString() ?? '',
      projectMemberId: json['projectMemberId']?.toString() ?? '',
      workerName: json['workerName']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      contractStart: json['contractStart']?.toString(),
      contractEnd: json['contractEnd']?.toString(),
      workedHours: (json['workedHours'] is num) ? (json['workedHours'] as num).toDouble() : 0.0,
      weeklyHours: (json['weeklyHours'] is num) ? (json['weeklyHours'] as num).toDouble() : 0.0,
      changeReason: json['changeReason']?.toString(),
      status: json['status'] is int ? json['status'] : 0,
      feedback: json['feedback'] != null ? EmployeeFeedback.fromJson(json['feedback']) : null,
    );
  }
}
