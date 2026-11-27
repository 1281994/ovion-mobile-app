class CandidateData {
  String? cityCode;
  String? stateCode;
  static final CandidateData _instance = CandidateData._internal();
  factory CandidateData() => _instance;
  CandidateData._internal();

  // Pantalla 1
  String? fullName;
  String? email;
  String? password;
  bool isCitizen = false;
  bool isOver18 = false;

  // Pantalla 2
  String? personalAddress;
  String? personalAddressOptional;
  String? phoneNumber;
  String? city;
  String? state;
  String? zipCode;

  // Pantalla 3
  String? workAvailability;
  int workAvailabilityIndex = 1;
  List<int> workAvailabilityIndexes = []; // <-- NUEVO

  String? jobTypeOfInterest;
  int jobTypeOfInterestIndex = 0;
  List<int> jobTypeOfInterestIndexes = []; // <-- NUEVO

  String? physicalRequirements;
  int physicalRequirementsIndex = 0;

  void clear() {
    fullName = null;
    email = null;
    password = null;
    isCitizen = false;
    isOver18 = false;
    personalAddress = null;
    personalAddressOptional = null;
    phoneNumber = null;
    city = null;
    state = null;
    zipCode = null;
    workAvailability = null;
    workAvailabilityIndex = 1;
    workAvailabilityIndexes = []; // <-- NUEVO

    jobTypeOfInterest = null;
    jobTypeOfInterestIndex = 0;
    jobTypeOfInterestIndexes = []; // <-- NUEVO

    physicalRequirements = null;
    physicalRequirementsIndex = 0;
  }
}
