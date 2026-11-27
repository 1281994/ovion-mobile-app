class SupervisorVacancy {
  final String vacancyId;
  final String vacancyTitle;
  final String location;
  final String city;
  final String state;
  final String? zipCode;
  final String description;
  final int requiredPositions;
  final String? startDate;
  final String? endDate;
  final String createdAt;
  final int status;
  final JobCategory jobCategory;
  final WorkAvailability workAvailability;
  final List<PhysicalRequirement> physicalRequirements;
  final List<Worker> workers;
  final List<SupervisorRef> supervisors;

  SupervisorVacancy({
    required this.vacancyId,
    required this.vacancyTitle,
    required this.location,
    required this.city,
    required this.state,
    this.zipCode,
    required this.description,
    required this.requiredPositions,
    this.startDate,
    this.endDate,
    required this.createdAt,
    required this.status,
    required this.jobCategory,
    required this.workAvailability,
    required this.physicalRequirements,
    required this.workers,
    required this.supervisors,
  });

  factory SupervisorVacancy.fromJson(Map<String, dynamic> json) {
    return SupervisorVacancy(
      vacancyId: json['vacancyId'] ?? '',
      vacancyTitle: json['vacancyTitle'] ?? '',
      location: json['location'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipCode'],
      description: json['description'] ?? '',
      requiredPositions: json['requiredPositions'] ?? 0,
      startDate: json['startDate'],
      endDate: json['endDate'],
      createdAt: json['createdAt'] ?? '',
      status: json['status'] ?? 0,
      jobCategory: JobCategory.fromJson(json['jobCategory'] ?? {}),
      workAvailability: WorkAvailability.fromJson(json['workAvailability'] ?? {}),
      physicalRequirements: (json['physicalRequirements'] as List<dynamic>?)
              ?.map((e) => PhysicalRequirement.fromJson(e))
              .toList() ??
          [],
      workers: (json['workers'] as List<dynamic>?)
              ?.map((e) => Worker.fromJson(e))
              .toList() ??
          [],
      supervisors: (json['supervisors'] as List<dynamic>?)
              ?.map((e) => SupervisorRef.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class JobCategory {
  final int id;
  final String name;

  JobCategory({required this.id, required this.name});

  factory JobCategory.fromJson(Map<String, dynamic> json) {
    return JobCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}

class WorkAvailability {
  final int id;
  final String name;

  WorkAvailability({required this.id, required this.name});

  factory WorkAvailability.fromJson(Map<String, dynamic> json) {
    return WorkAvailability(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}

class PhysicalRequirement {
  final int id;
  final String name;

  PhysicalRequirement({required this.id, required this.name});

  factory PhysicalRequirement.fromJson(Map<String, dynamic> json) {
    return PhysicalRequirement(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}

class Worker {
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
  final WorkerFeedback feedback;
  final String changeReason;
  final int status;

  Worker({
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

  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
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
      feedback: WorkerFeedback.fromJson(json['feedback'] ?? {}),
      changeReason: json['changeReason'] ?? '',
      status: json['status'] ?? 0,
    );
  }
}

class WorkerFeedback {
  final String feedbackId;
  final int rating;
  final String comment;

  WorkerFeedback({
    required this.feedbackId,
    required this.rating,
    required this.comment,
  });

  factory WorkerFeedback.fromJson(Map<String, dynamic> json) {
    return WorkerFeedback(
      feedbackId: json['feedbackId'] ?? '',
      rating: json['rating'] ?? 0,
      comment: json['comment'] ?? '',
    );
  }
}

class SupervisorRef {
  final String supervisorId;
  final String supervisorName;

  SupervisorRef({required this.supervisorId, required this.supervisorName});

  factory SupervisorRef.fromJson(Map<String, dynamic> json) {
    return SupervisorRef(
      supervisorId: json['supervisorId'] ?? '',
      supervisorName: json['supervisorName'] ?? '',
    );
  }
}
