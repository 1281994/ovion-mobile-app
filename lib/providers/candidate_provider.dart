import 'package:flutter/material.dart';
import '../models/candidate_data.dart';

class CandidateProvider extends ChangeNotifier {
  CandidateData _candidate = CandidateData();

  CandidateData get candidate => _candidate;

  void update({
    String? fullName,
    String? email,
    String? password,
    String? personalAddress,
    String? personalAddressOptional,
    String? phoneNumber,
    String? city,
    String? state,
    String? zipCode,
    List<int>? workAvailabilityIndexes,
    List<int>? jobTypeOfInterestIndexes,
    int? physicalRequirementsIndex,
  }) {
    if (fullName != null) _candidate.fullName = fullName;
    if (email != null) _candidate.email = email;
    if (password != null) _candidate.password = password;
    if (personalAddress != null) _candidate.personalAddress = personalAddress;
    if (personalAddressOptional != null) _candidate.personalAddressOptional = personalAddressOptional;
    if (phoneNumber != null) _candidate.phoneNumber = phoneNumber;
    if (city != null) _candidate.city = city;
    if (state != null) _candidate.state = state;
    if (zipCode != null) _candidate.zipCode = zipCode;
    if (workAvailabilityIndexes != null) _candidate.workAvailabilityIndexes = workAvailabilityIndexes;
    if (jobTypeOfInterestIndexes != null) _candidate.jobTypeOfInterestIndexes = jobTypeOfInterestIndexes;
    if (physicalRequirementsIndex != null) _candidate.physicalRequirementsIndex = physicalRequirementsIndex;
    notifyListeners();
  }

  void clear() {
    _candidate = CandidateData();
    notifyListeners();
  }
}
