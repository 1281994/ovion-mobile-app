import 'client_vacancy_employee_model.dart';

class ClientProjectSupervisor {
  final String supervisorId;
  final String supervisorName;

  ClientProjectSupervisor({
    required this.supervisorId,
    required this.supervisorName,
  });

  factory ClientProjectSupervisor.fromJson(Map<String, dynamic> json) {
    return ClientProjectSupervisor(
      supervisorId: json['supervisorId'] ?? '',
      supervisorName: json['supervisorName'] ?? '',
    );
  }
}

class ClientProject {
  final String projectId;
  final String name;
  final String description;
  final String? startDate; // Change to nullable as per JSON
  final String? endDate; // Change to nullable as per JSON
  final String enterpriseId;
  final String enterpriseName;
  final String createdByUser;
  final String createdAt;
  final int status;
  final List<ClientProjectSupervisor> supervisors;
  final List<ClientVacancyEmployee> workers;

  ClientProject({
    required this.projectId,
    required this.name,
    required this.description,
    this.startDate,
    this.endDate,
    required this.enterpriseId,
    required this.enterpriseName,
    required this.createdByUser,
    required this.createdAt,
    required this.status,
    required this.supervisors,
    required this.workers,
  });

  factory ClientProject.fromJson(Map<String, dynamic> json) {
    final supervisorsList =
        (json['supervisors'] as List<dynamic>?)
            ?.map((e) => ClientProjectSupervisor.fromJson(e))
            .toList() ??
        [];

    final workersList =
        (json['workers'] as List<dynamic>?)
            ?.map((e) => ClientVacancyEmployee.fromJson(e))
            .toList() ??
        [];

    return ClientProject(
      projectId: json['projectId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      startDate: json['startDate'],
      endDate: json['endDate'],
      enterpriseId: json['enterpriseId'] ?? '',
      enterpriseName: json['enterpriseName'] ?? '',
      createdByUser: json['createdbyuser'] ?? '',
      createdAt:
          json['createdat'] ??
          json['createdAt'] ??
          '', // Handle case sensitivity just in case
      status: json['status'] ?? 0,
      supervisors: supervisorsList,
      workers: workersList,
    );
  }
}

class ClientProjectResponse {
  final List<ClientProject> data;
  final int totalRecords;
  final int totalPages;
  final int pageNumber;
  final int pageSize;

  ClientProjectResponse({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.pageNumber,
    required this.pageSize,
  });

  factory ClientProjectResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] as List<dynamic>? ?? [];
    return ClientProjectResponse(
      data: list.map((e) => ClientProject.fromJson(e)).toList(),
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      pageNumber: json['pageNumber'] ?? 1,
      pageSize: json['pageSize'] ?? 10,
    );
  }
}
