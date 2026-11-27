import 'package:flutter/material.dart';
import '../models/company_data.dart';

class CompanyProvider extends ChangeNotifier {
  CompanyData _company = CompanyData();

  CompanyData get company => _company;

  void update({
    String? name,
    String? reason,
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
    String? legalName,
    String? phoneNumber,
    String? email,
    String? password,
  }) {
    _company = _company.copyWith(
      name: name,
      reason: reason,
      sector: sector,
      sectorId: sectorId,
      sectorIndex: sectorIndex,
      numberOfEmployees: numberOfEmployees,
      numberOfEmployeesValue: numberOfEmployeesValue,
      addressOptional: addressOptional,
      state: state,
      stateCode: stateCode,
      city: city,
      cityCode: cityCode,
      legalName: legalName,
      phoneNumber: phoneNumber,
      email: email,
      password: password,
    );
    notifyListeners();
  }

  void clear() {
    _company = CompanyData();
    notifyListeners();
  }
}