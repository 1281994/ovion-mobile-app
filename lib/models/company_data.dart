class CompanyData {
  String? name;
  String? sector;
  String? sectorId;
  int? sectorIndex;
  String? numberOfEmployees;
  int? numberOfEmployeesValue;
  String? addressOptional;
  String? state;
  String? stateCode;
  String? city;
  String? cityCode;
  String? reason;
  bool? isAcceptedTerminus;
  bool? isAcceptedConditions;
  String? legalName;
  String? phoneNumber;
  String? email;
  String? password;

  CompanyData({
  this.name,
  this.sector,
  this.sectorId,
  this.sectorIndex,
  this.numberOfEmployees,
  this.numberOfEmployeesValue,
    this.addressOptional,
    this.state,
    this.stateCode,
    this.city,
    this.cityCode,
    this.reason,
    this.isAcceptedTerminus = true,
    this.isAcceptedConditions = true,
    this.legalName,
    this.phoneNumber,
    this.email,
    this.password,
  });

  CompanyData copyWith({
  String? name,
  String? sector,
  String? sectorId,
  int? sectorIndex,
  String? numberOfEmployees,
  int? numberOfEmployeesValue,
    String? addressOptional,
    String? state,
    String? stateCode,
    String? city,
    String? cityCode,
    String? reason,
    bool? isAcceptedTerminus,
    bool? isAcceptedConditions,
    String? legalName,
    String? phoneNumber,
    String? email,
    String? password,
  }) {
    return CompanyData(
  name: name ?? this.name,
  sector: sector ?? this.sector,
  sectorId: sectorId ?? this.sectorId,
  sectorIndex: sectorIndex ?? this.sectorIndex,
  numberOfEmployees: numberOfEmployees ?? this.numberOfEmployees,
  numberOfEmployeesValue: numberOfEmployeesValue ?? this.numberOfEmployeesValue,
      addressOptional: addressOptional ?? this.addressOptional,
      state: state ?? this.state,
      stateCode: stateCode ?? this.stateCode,
      city: city ?? this.city,
      cityCode: cityCode ?? this.cityCode,
      reason: reason ?? this.reason,
      isAcceptedTerminus: isAcceptedTerminus ?? this.isAcceptedTerminus,
      isAcceptedConditions: isAcceptedConditions ?? this.isAcceptedConditions,
      legalName: legalName ?? this.legalName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }
}