import 'package:flutter/material.dart';
import '../models/w4_form_data.dart';

class W4FormProvider extends ChangeNotifier {
  W4FormData _form = W4FormData(
    name: '',
    businessName: '',
    federalTaxClassification: '',
    llcClassification: '',
    hasForeignPartners: false,
    exemptPayeeCode: '',
    fatcaExemptionCode: '',
    address: '',
    city: '',
    state: '',
    zip: '',
    requester: '',
    accountNumbers: '',
  );

  W4FormData get form => _form;

  void update({
    String? name,
    String? businessName,
    String? federalTaxClassification,
    String? llcClassification,
    bool? hasForeignPartners,
    String? exemptPayeeCode,
    String? fatcaExemptionCode,
    String? address,
    String? city,
    String? state,
    String? zip,
    String? requester,
    String? accountNumbers,
  }) {
    _form = _form.copyWith(
      name: name,
      businessName: businessName,
      federalTaxClassification: federalTaxClassification,
      llcClassification: llcClassification,
      hasForeignPartners: hasForeignPartners,
      exemptPayeeCode: exemptPayeeCode,
      fatcaExemptionCode: fatcaExemptionCode,
      address: address,
      city: city,
      state: state,
      zip: zip,
      requester: requester,
      accountNumbers: accountNumbers,
    );
    notifyListeners();
  }

  void clear() {
    _form = W4FormData(
      name: '',
      businessName: '',
      federalTaxClassification: '',
      llcClassification: '',
      hasForeignPartners: false,
      exemptPayeeCode: '',
      fatcaExemptionCode: '',
      address: '',
      city: '',
      state: '',
      zip: '',
      requester: '',
      accountNumbers: '',
    );
    notifyListeners();
  }
}