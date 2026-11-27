class SupervisorProject {
  final String projectId;
  final String name;
  final String description;
  final String? startDate;
  final String? endDate;
  final String enterpriseId;
  final String enterpriseName;
  final String createdBy;
  final String createdAt;
  final int status;
  final List<SupervisorRef> supervisors;
  final List<dynamic> workers;

  SupervisorProject({
    required this.projectId,
    required this.name,
    required this.description,
    this.startDate,
    this.endDate,
    required this.enterpriseId,
    required this.enterpriseName,
    required this.createdBy,
    required this.createdAt,
    required this.status,
    required this.supervisors,
    required this.workers,
  });

  factory SupervisorProject.fromJson(Map<String, dynamic> json) {
    return SupervisorProject(
      projectId: json['projectId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      startDate: json['startDate'],
      endDate: json['endDate'],
      enterpriseId: json['enterpriseId'] ?? '',
      enterpriseName: json['enterpriseName'] ?? '',
      createdBy: json['createdbyuser'] ?? '',
      createdAt: json['createdAt'] ?? '',
      status: json['status'] ?? 0,
      supervisors: (json['supervisors'] as List<dynamic>?)
              ?.map((e) => SupervisorRef.fromJson(e))
              .toList() ??
          [],
      workers: json['workers'] ?? [],
    );
  }
}

class SupervisorRef {
  final String supervisorId;
  final String supervisorName;

  SupervisorRef({
    required this.supervisorId,
    required this.supervisorName,
  });

  factory SupervisorRef.fromJson(Map<String, dynamic> json) {
    return SupervisorRef(
      supervisorId: json['supervisorId'] ?? '',
      supervisorName: json['supervisorName'] ?? '',
    );
  }
}
