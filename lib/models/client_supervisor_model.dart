class ClientSupervisor {
  final String userId;
  final String userName;
  final String tag;
  final String email;
  final bool emailConfirmed;
  final String phoneNumber;
  final String addressOne;
  final String addressTwo;
  final String city;
  final String state;
  final String zipCode;
  final bool isOver18;
  final bool isCitizen;
  final int status;
  final String createdAt;
  final List<AssignedProject> assignedProjects;

  ClientSupervisor({
    required this.userId,
    required this.userName,
    required this.tag,
    required this.email,
    required this.emailConfirmed,
    required this.phoneNumber,
    required this.addressOne,
    required this.addressTwo,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.isOver18,
    required this.isCitizen,
    required this.status,
    required this.createdAt,
    required this.assignedProjects,
  });

  factory ClientSupervisor.fromJson(Map<String, dynamic> json) {
    return ClientSupervisor(
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      tag: json['tag'] ?? '',
      email: json['email'] ?? '',
      emailConfirmed: json['emailConfirmed'] ?? false,
      phoneNumber: json['phonenumber'] ?? '',
      addressOne: json['addressone'] ?? '',
      addressTwo: json['addresstwo'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipcode'] ?? '',
      isOver18: json['isover18'] ?? false,
      isCitizen: json['iscitizen'] ?? false,
      status: json['status'] ?? 0,
      createdAt: json['createdat'] ?? '',
      assignedProjects: (json['assignedProjects'] as List<dynamic>?)
              ?.map((e) => AssignedProject.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class AssignedProject {
  final String projectId;
  final String name;

  AssignedProject({
    required this.projectId,
    required this.name,
  });

  factory AssignedProject.fromJson(Map<String, dynamic> json) {
    return AssignedProject(
      projectId: json['projectId'] ?? '',
      name: json['name'] ?? '',
    );
  }
}

class SupervisorResponse {
  final List<ClientSupervisor> data;
  final int totalRecords;
  final int totalPages;

  SupervisorResponse({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
  });

  factory SupervisorResponse.fromJson(Map<String, dynamic> json) {
    return SupervisorResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) => ClientSupervisor.fromJson(e))
              .toList() ??
          [],
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}
