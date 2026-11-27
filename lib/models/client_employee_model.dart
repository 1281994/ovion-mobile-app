class ClientEmployee {
  final String id;
  final String applicantId;
  final String applicantName;
  final String lastPostulatedPosition;
  final String lastEnterprise;
  final HireDetails? hireDetails;

  ClientEmployee({
    required this.id,
    required this.applicantId,
    required this.applicantName,
    required this.lastPostulatedPosition,
    required this.lastEnterprise,
    this.hireDetails,
  });

  factory ClientEmployee.fromJson(Map<String, dynamic> json) {
    final applicant = json['applicant'] ?? {};
    return ClientEmployee(
      id: json['id'] ?? '',
      applicantId: applicant['userId'] ?? '',
      applicantName: applicant['userName'] ?? 'Unknown',
      lastPostulatedPosition: json['lastPostulatedPosition'] ?? '',
      lastEnterprise: json['lastEnterprise'] ?? '',
      hireDetails: json['hire'] != null
          ? HireDetails.fromJson(json['hire'])
          : null,
    );
  }
}

class HireDetails {
  final String vacancyTitle;
  final String location;
  final String workModality;
  final String enterpriseName;
  final String startDate;
  final String endDate;
  final double? agreedSalary;
  final int status;
  // New fields
  final String postulatedAt;
  final String finalistAt;
  final String hiringDate;
  final List<EmployeeDocument> documents;

  HireDetails({
    required this.vacancyTitle,
    required this.location,
    required this.workModality,
    required this.enterpriseName,
    required this.startDate,
    required this.endDate,
    this.agreedSalary,
    required this.status,
    required this.postulatedAt,
    required this.finalistAt,
    required this.hiringDate,
    required this.documents,
  });

  factory HireDetails.fromJson(Map<String, dynamic> json) {
    final application = json['application'] ?? {};
    final vacancy = application['vacancy'] ?? {};
    final hire = application['hire'] ?? {};
    final enterprise = vacancy['enterprise'] ?? {};
    final workAvailability = vacancy['workAvailability'] ?? {};

    var docsList = <EmployeeDocument>[];
    if (application['documents'] != null) {
      docsList = (application['documents'] as List)
          .map((i) => EmployeeDocument.fromJson(i))
          .toList();
    }

    return HireDetails(
      vacancyTitle: vacancy['vacancyTitle'] ?? '',
      location:
          vacancy['location'] ??
          '${vacancy['city'] ?? ''}, ${vacancy['state'] ?? ''}',
      workModality: workAvailability['name'] ?? 'N/A',
      enterpriseName: enterprise['name'] ?? '',
      startDate: hire['startDate'] ?? '',
      endDate: hire['endDate'] ?? '',
      agreedSalary: (hire['agreedSalary'] as num?)?.toDouble(),
      status: json['status'] ?? 0,
      // New fields parsing
      postulatedAt: application['postulatedAt'] ?? '',
      finalistAt: application['finalistAt'] ?? '',
      hiringDate: json['hiringDate'] ?? '',
      documents: docsList,
    );
  }
}

class EmployeeDocument {
  final String documentId;
  final String name;
  final int type;

  EmployeeDocument({
    required this.documentId,
    required this.name,
    required this.type,
  });

  factory EmployeeDocument.fromJson(Map<String, dynamic> json) {
    return EmployeeDocument(
      documentId: json['documentId'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 0,
    );
  }
}

class EmployeeResponse {
  final List<ClientEmployee> data;
  final int totalRecords;
  final int totalPages;

  EmployeeResponse({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
  });

  factory EmployeeResponse.fromJson(Map<String, dynamic> json) {
    return EmployeeResponse(
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => ClientEmployee.fromJson(e))
              .toList() ??
          [],
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}
