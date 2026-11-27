import 'package:flutter/material.dart';
import '../../../models/company_data.dart';

class CompanyDataProvider extends InheritedWidget {
  final CompanyData companyData;
  final void Function(CompanyData) updateCompanyData;

  const CompanyDataProvider({
    super.key,
    required this.companyData,
    required this.updateCompanyData,
    required super.child,
  });

  static CompanyDataProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CompanyDataProvider>();
  }

  @override
  bool updateShouldNotify(CompanyDataProvider oldWidget) {
    return companyData != oldWidget.companyData;
  }
}
