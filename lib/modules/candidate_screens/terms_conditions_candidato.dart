import 'package:flutter/material.dart';

class TermsConditionsCandidatoPage extends StatefulWidget {
  const TermsConditionsCandidatoPage({super.key});

  @override
  State<TermsConditionsCandidatoPage> createState() =>
      _TermsConditionsCandidatoPageState();
}

class _TermsConditionsCandidatoPageState
    extends State<TermsConditionsCandidatoPage> {
  bool _agreeTerms = false;
  bool _agreeConditions = false;

  @override
  Widget build(BuildContext context) {
    const buttonColor = Color.fromARGB(255, 218, 108, 33);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/candidato-page3',
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Panel de términos y condiciones con contenido personalizado
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER
                          Container(
                            margin: const EdgeInsets.only(bottom: 32),
                            padding: const EdgeInsets.only(bottom: 16),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Color(0xFFF47920),
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  "TERMS AND CONDITIONS OF USE",
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFF47920),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'FOR THE "OVION" MOBILE APPLICATION',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // INTRODUCTION
                          _sectionTitle("INTRODUCTION"),
                          _sectionText(
                            'This document sets forth the TERMS AND CONDITIONS OF USE (hereinafter, "TERMS") governing access to and use of the mobile application called "OVION" (hereinafter, the "Application"), developed and managed by OVION\'s internal staffing team (hereinafter, "OVION" or "We"). By using the Application, you expressly and unreservedly accept all the TERMS contained herein.',
                          ),
                          // SECTION 1
                          _sectionTitle("1. PURPOSE"),
                          _sectionText(
                            'The purpose of the Application is to provide a digital platform for recruitment, management, and labor tracking that connects individuals seeking employment (hereinafter, "Candidates") with organizations requiring human talent (hereinafter, "Companies"). It also supports operational users known as Supervisors and OVION internal staff such as Recruiters and Administrators.',
                          ),
                          // SECTION 2
                          _sectionTitle(
                            "2. ACCEPTANCE AND MODIFICATION OF TERMS",
                          ),
                          _sectionText(
                            "Using the Application implies express acceptance of these TERMS. OVION may modify, update, or revise these TERMS at any time, and such modifications will take effect once published in the Application. Users are responsible for periodically reviewing the TERMS.",
                          ),
                          // SECTION 3
                          _sectionTitle("3. USERS AND REGISTRATION"),
                          _sectionText("User profiles include:"),
                          _sectionList([
                            "Candidates",
                            "Companies",
                            "Supervisors",
                            "Recruiters (internal to OVION)",
                            "Administrators (internal to OVION)",
                          ]),
                          _sectionText(
                            "Each user must register by providing truthful and updated information. OVION reserves the right to verify and validate the data provided.",
                          ),
                          // SECTION 4
                          _sectionTitle("4. AVAILABLE SERVICES"),
                          _sectionText("OVION offers:"),
                          _sectionList([
                            "Free registration for Candidates",
                            "Free job application submissions",
                            "Automated assignment to vacancies based on profiles",
                            "Vacancy posting and tracking for Companies",
                            "Employee, schedule, project, and report management",
                            "On-site personnel supervision",
                            "Secure document handling",
                          ]),
                          // SECTION 5
                          _sectionTitle("5. PERSONAL DATA PROTECTION"),
                          _sectionText(
                            "OVION collects and stores personal data in accordance with applicable U.S. federal and state laws, including the California Consumer Privacy Act (CCPA), the Children's Online Privacy Protection Act (COPPA), and other relevant regulations. Technical and administrative measures are implemented to ensure the confidentiality, integrity, and availability of the data.",
                          ),
                          // SECTION 6
                          _sectionTitle("6. CONFIDENTIALITY"),
                          _sectionText(
                            "All information processed within the Application is considered confidential. Users agree not to disclose such information without prior written authorization from OVION.",
                          ),
                          // SECTION 7
                          _sectionTitle("7. INTELLECTUAL PROPERTY RIGHTS"),
                          _sectionText(
                            "All rights over the Application, its design, content, brand, logos, and features belong to OVION. Reproduction, distribution, modification, or unauthorized use is strictly prohibited.",
                          ),
                          // SECTION 8
                          _sectionTitle("8. LIMITATION OF LIABILITY"),
                          _sectionText(
                            "OVION does not guarantee that the Application will operate uninterrupted or error-free. It shall not be liable for indirect damages resulting from use of the Application. Users agree to use the Application at their own risk.",
                          ),
                          // SECTION 9
                          _sectionTitle(
                            "9. ACCOUNT CANCELLATION AND TERMINATION OF SERVICE",
                          ),
                          _sectionText(
                            "Users may deactivate their accounts at any time without penalty. OVION may cancel accounts that violate these TERMS or misuse the platform.",
                          ),
                          // SECTION 10
                          _sectionTitle("10. MINOR POLICY"),
                          _sectionText(
                            "Use of the Application is strictly limited to individuals aged 18 or older. By registering, users declare and guarantee they are at least 18 years old. OVION reserves the right to delete accounts created by minors without legal authorization.",
                          ),
                          // SECTION 11
                          _sectionTitle(
                            "11. USE OF COOKIES AND SIMILAR TECHNOLOGIES",
                          ),
                          _sectionText(
                            "The Application may use cookies, web beacons, and similar technologies to enhance user experience, analyze trends, manage the site, and gather statistical data. By using the Application, the user consents to the use of such technologies in accordance with OVION's Cookie Policy.",
                          ),
                          // SECTION 12
                          _sectionTitle("12. JURISDICTION AND APPLICABLE LAW"),
                          _sectionText(
                            "These TERMS are governed by the laws of the United States. Any disputes shall be submitted to the competent courts in the state of Delaware, unless otherwise required by applicable law.",
                          ),
                          // SECTION 13
                          _sectionTitle("13. DISPUTE RESOLUTION"),
                          _sectionText(
                            "The parties agree to attempt to amicably resolve any dispute. If this is not possible, arbitration will be pursued in accordance with the rules of the American Arbitration Association (AAA).",
                          ),
                          // SECTION 14
                          _sectionTitle("14. REGULATORY COMPLIANCE"),
                          _sectionText(
                            "OVION complies with applicable U.S. laws and regulations, including those related to labor, consumer protection, electronic commerce, and data privacy.",
                          ),
                          // SECTION 15
                          _sectionTitle("15. INFORMATION SECURITY POLICY"),
                          _sectionText(
                            "OVION applies appropriate technical and organizational controls to protect the information in the Application against loss, misuse, and unauthorized access. This includes encryption, multi-factor authentication, and continuous monitoring.",
                          ),
                          // SECTION 16
                          _sectionTitle("16. CONTACT"),
                          _sectionText(
                            "For inquiries, complaints, or requests related to these TERMS, users may contact OVION's support team via the official email: soporte@ovion.app",
                          ),
                          // PRIVACY POLICY HEADER
                          Container(
                            margin: const EdgeInsets.only(bottom: 32, top: 48),
                            padding: const EdgeInsets.only(bottom: 16),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Color(0xFFF47920),
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  "PRIVACY POLICY",
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFF47920),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'OF THE "OVION" MOBILE APPLICATION',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // PRIVACY INTRODUCTION
                          _sectionTitle("INTRODUCTION"),
                          _sectionText(
                            "This Privacy Policy outlines the types of personal data collected, the methods of processing and protection, and the rights of users of the mobile application \"OVION\" (hereinafter, \"the Application\"), operated by OVION's internal staffing team (hereinafter, \"OVION\"). This policy complies with applicable data privacy laws in the United States, including the California Consumer Privacy Act (CCPA), the Children's Online Privacy Protection Act (COPPA), and other relevant federal and state privacy regulations.",
                          ),
                          // PRIVACY SECTION 1
                          _sectionTitle("1. DATA CONTROLLER"),
                          _sectionText(
                            "OVION is the legal entity responsible for the processing of personal data provided by users through the Application. For inquiries related to personal data, users may contact OVION at: soporte@ovion.app.",
                          ),
                          // PRIVACY SECTION 2
                          _sectionTitle("2. TYPES OF DATA COLLECTED"),
                          _sectionText(
                            "The data collected varies depending on the user profile:",
                          ),
                          _sectionList([
                            "Candidates: name, surname, address, email, phone number, date of birth, nationality, work history, CV, W-4/W-9 forms, job preferences, and electronic signatures.",
                            "Companies: legal name, sector, location, contact details, HR policies, job postings.",
                            "Supervisors and Recruiters: name, contact information, assignment history.",
                            "Technical Information: login credentials (encrypted), session logs, navigation logs, activity logs.",
                          ]),
                          // PRIVACY SECTION 3
                          _sectionTitle("3. PURPOSES OF DATA PROCESSING"),
                          _sectionText(
                            "Personal data is used for the following purposes:",
                          ),
                          _sectionList([
                            "To provide recruitment and job-matching services.",
                            "To verify user identity and manage user accounts.",
                            "To communicate with users regarding updates and services.",
                            "To generate analytics and reports for service improvement.",
                            "To comply with legal and regulatory obligations.",
                          ]),
                          // PRIVACY SECTION 4
                          _sectionTitle("4. LEGAL BASIS FOR PROCESSING"),
                          _sectionText(
                            "The legal basis for data processing includes:",
                          ),
                          _sectionList([
                            "User consent.",
                            "Fulfillment of a contractual or pre-contractual relationship.",
                            "Compliance with legal obligations.",
                            "Legitimate business interests of OVION in providing and improving services.",
                          ]),
                          // PRIVACY SECTION 5
                          _sectionTitle("5. DATA RETENTION"),
                          _sectionText(
                            "Personal data will be retained only as long as necessary for the purposes outlined or as required by U.S. federal and state laws. Once the retention period expires, data will be securely deleted or anonymized.",
                          ),
                          // PRIVACY SECTION 6
                          _sectionTitle("6. DATA SHARING AND TRANSFER"),
                          _sectionText(
                            "OVION does not sell or lease personal data. Data may be shared with:",
                          ),
                          _sectionList([
                            "Internal teams (Recruiters, Administrators) for operational purposes.",
                            "Companies using the platform for job assignments.",
                            "Legal authorities, when legally required.",
                            "Third-party service providers under strict confidentiality agreements and with proper data protection safeguards.",
                          ]),
                          // PRIVACY SECTION 7
                          _sectionTitle("7. DATA SECURITY"),
                          _sectionText(
                            "OVION implements technical and organizational measures to protect personal data, including:",
                          ),
                          _sectionList([
                            "Encrypted storage and secure servers.",
                            "Access controls and authentication.",
                            "Regular audits and monitoring.",
                          ]),
                          // PRIVACY SECTION 8
                          _sectionTitle("8. USER RIGHTS UNDER U.S. LAW"),
                          _sectionText(
                            "Users may exercise the following rights where applicable:",
                          ),
                          _sectionList([
                            "Right to know what personal information is collected.",
                            "Right to request deletion of their data.",
                            "Right to opt-out of the sale of personal data (if applicable).",
                            "Right to access and correct their personal data.",
                            "Right to non-discrimination for exercising privacy rights.",
                          ]),
                          _sectionText(
                            "Requests must be submitted in writing to soporte@ovion.app. OVION will respond in accordance with applicable U.S. law, typically within 45 days.",
                          ),
                          // PRIVACY SECTION 9
                          _sectionTitle("9. USE OF COOKIES"),
                          _sectionText(
                            "The Application uses cookies and similar technologies to enhance the user experience, perform analytics, and ensure proper functionality. Users may configure their devices to reject cookies, although some services may not function properly.",
                          ),
                          // PRIVACY SECTION 10
                          _sectionTitle("10. POLICY REGARDING MINORS"),
                          _sectionText(
                            "The Application is intended for users aged 18 or older. OVION does not knowingly collect data from individuals under 13 years of age in compliance with COPPA. If such data is detected, it will be deleted immediately.",
                          ),
                          // PRIVACY SECTION 11
                          _sectionTitle("11. POLICY UPDATES"),
                          _sectionText(
                            "This Privacy Policy may be updated from time to time. Users will be notified of any significant changes through the Application. Continued use of the Application after changes implies acceptance of the updated policy.",
                          ),
                          // PRIVACY SECTION 12
                          _sectionTitle("12. APPLICABLE LAW AND JURISDICTION"),
                          _sectionText(
                            "This Policy is governed by the laws of the United States. Any disputes will be resolved under the jurisdiction of the competent courts in the state of Delaware, unless otherwise required by applicable law.",
                          ),
                          const SizedBox(height: 32),
                          Divider(color: Colors.grey),
                          const SizedBox(height: 16),
                          const Center(
                            child: Text(
                              "END OF DOCUMENT",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Primer checkbox en una fila
                Row(
                  children: [
                    Checkbox(
                      value: _agreeTerms,
                      onChanged: (val) {
                        setState(() {
                          _agreeTerms = val ?? false;
                        });
                      },
                      activeColor: buttonColor,
                    ),
                    const Text(
                      "I agree the terms",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Segundo checkbox en otra fila
                Row(
                  children: [
                    Checkbox(
                      value: _agreeConditions,
                      onChanged: (val) {
                        setState(() {
                          _agreeConditions = val ?? false;
                        });
                      },
                      activeColor: buttonColor,
                    ),
                    const Text(
                      "I agree the conditions",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                // Fila de botones
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/candidato-page3',
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          "Previous step",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: (_agreeTerms && _agreeConditions)
                            ? () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  '/candidato-page4',
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          disabledBackgroundColor: buttonColor.withValues(
                            alpha: 0.5,
                          ),
                        ),
                        child: const Text(
                          "Next step",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 16),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFFF47920),
        ),
      ),
    );
  }

  static Widget _sectionText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black87,
          height: 1.5,
        ),
      ),
    );
  }

  static Widget _sectionList(List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items
            .map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "• ",
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    Expanded(
                      child: Text(
                        e,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
