class ClientVacancyProject {
  final String projectId;
  final String name;

  ClientVacancyProject({required this.projectId, required this.name});

  factory ClientVacancyProject.fromJson(Map<String, dynamic> json) {
    return ClientVacancyProject(
      projectId: json['projectId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

class ClientVacancyitem {
  final int id;
  final String name;
  ClientVacancyitem({required this.id, required this.name});
  factory ClientVacancyitem.fromJson(Map<String, dynamic> json) {
    return ClientVacancyitem(
        id: json['id'] is int ? json['id'] : 0,
        name: json['name']?.toString() ?? '');
  }
}

class ClientVacancySupervisor {
    final String supervisorId; // Assuming distinct ID might exist or just use name
    final String supervisorName;
    ClientVacancySupervisor({this.supervisorId = '', required this.supervisorName});
    factory ClientVacancySupervisor.fromJson(Map<String, dynamic> json) {
        return ClientVacancySupervisor(
            supervisorId: json['supervisorId']?.toString() ?? '',
            supervisorName: json['supervisorName']?.toString() ?? json['name']?.toString() ?? '', // Fallback
        );
    }
}

class ClientVacancyPost {
    final String postId;
    final int status;
    final String updatedAt;
    
    ClientVacancyPost({
        required this.postId,
        required this.status,
        required this.updatedAt,
    });
    
    factory ClientVacancyPost.fromJson(Map<String, dynamic> json) {
        return ClientVacancyPost(
            postId: json['postId']?.toString() ?? '',
            status: json['status'] is int ? json['status'] : 0,
            updatedAt: json['updatedAt']?.toString() ?? '',
        );
    }
}

class ClientVacancyWorker {
  final String userId;
  final String workerName;

  ClientVacancyWorker({
    required this.userId,
    required this.workerName,
  });

  factory ClientVacancyWorker.fromJson(Map<String, dynamic> json) {
    return ClientVacancyWorker(
      userId: json['userId']?.toString() ?? '',
      workerName: json['workerName']?.toString() ?? '',
    );
  }
}

class ClientVacancy {
  final String vacancyId;
  final String vacancyTitle;
  final String location;
  final String city;
  final String state;
  final String zipCode;
  final String description;
  final int requiredPositions;
  final String startDate;
  final String endDate;
  final String createdAt;
  final int status;
  
  // Nested Objects
  final ClientVacancyProject? project;
  final ClientVacancyitem? jobCategory;
  final ClientVacancyitem? workAvailability;
  final List<ClientVacancyitem> physicalRequirements;
  final List<ClientVacancySupervisor> supervisors;
  final List<ClientVacancyWorker> workers; // New Field
  final ClientVacancyPost? post;

  ClientVacancy({
    required this.vacancyId,
    required this.vacancyTitle,
    required this.location,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.description,
    required this.requiredPositions,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.status,
    this.project,
    this.jobCategory,
    this.workAvailability,
    this.physicalRequirements = const [],
    this.supervisors = const [],
    this.workers = const [], // Initialize
    this.post,
  });

  factory ClientVacancy.fromJson(Map<String, dynamic> json) {
    return ClientVacancy(
      vacancyId: json['vacancyId']?.toString() ?? '',
      vacancyTitle: json['vacancyTitle']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      zipCode: json['zipCode']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      requiredPositions: json['requiredPositions'] is int ? json['requiredPositions'] : 0,
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      status: json['status'] is int ? json['status'] : 0,
      project: json['project'] != null ? ClientVacancyProject.fromJson(json['project']) : null,
      jobCategory: json['jobCategory'] != null ? ClientVacancyitem.fromJson(json['jobCategory']) : null,
      workAvailability: json['workAvailability'] != null ? ClientVacancyitem.fromJson(json['workAvailability']) : null,
      physicalRequirements: (json['physicalRequirements'] as List<dynamic>?)
          ?.map((e) => ClientVacancyitem.fromJson(e))
          .toList() ?? [],
      supervisors: (json['supervisors'] as List<dynamic>?)
          ?.map((e) => ClientVacancySupervisor.fromJson(e))
          .toList() ?? [],
      workers: (json['workers'] as List<dynamic>?)
          ?.map((e) => ClientVacancyWorker.fromJson(e))
          .toList() ?? [],
      post: json['post'] != null ? ClientVacancyPost.fromJson(json['post']) : null,
    );
  }
}

