class W4FormData {
  String name;
  String businessName;
  String federalTaxClassification;
  String llcClassification;
  bool hasForeignPartners;
  String exemptPayeeCode;
  String fatcaExemptionCode;
  String address;
  String city;
  String state;
  String zip;
  String requester;
  String accountNumbers;

  W4FormData({
    required this.name,
    required this.businessName,
    required this.federalTaxClassification,
    required this.llcClassification,
    required this.hasForeignPartners,
    required this.exemptPayeeCode,
    required this.fatcaExemptionCode,
    required this.address,
    required this.city,
    required this.state,
    required this.zip,
    required this.requester,
    required this.accountNumbers,
  });

  W4FormData copyWith({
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
    return W4FormData(
      name: name ?? this.name,
      businessName: businessName ?? this.businessName,
      federalTaxClassification: federalTaxClassification ?? this.federalTaxClassification,
      llcClassification: llcClassification ?? this.llcClassification,
      hasForeignPartners: hasForeignPartners ?? this.hasForeignPartners,
      exemptPayeeCode: exemptPayeeCode ?? this.exemptPayeeCode,
      fatcaExemptionCode: fatcaExemptionCode ?? this.fatcaExemptionCode,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      zip: zip ?? this.zip,
      requester: requester ?? this.requester,
      accountNumbers: accountNumbers ?? this.accountNumbers,
    );
  }
}