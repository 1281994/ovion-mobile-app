import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../widgets/custom_alert_dialog.dart';
import '../../../models/candidate_data.dart';
import 'package:http/http.dart' as http;
import '../../../widgets/custom_main_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/progress_bar_steps.dart';

class CandidatoPage4 extends StatelessWidget {
  const CandidatoPage4({super.key});

  @override
  Widget build(BuildContext context) {
    final candidate = CandidateData();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/terms_conditions_candidato',
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/terms_conditions_candidato',
                      (route) => false,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 30),
                    height: 55,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C252F),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        const Icon(Icons.arrow_back, color: Colors.white),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Sign up candidate',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color((0xFF161616)),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    border: const Border(
                      top: BorderSide(
                        color: Color.fromARGB(255, 218, 108, 33),
                        width: 3,
                      ),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ProgressBarSteps(currentStep: 4),
                        const SizedBox(height: 24),
                        const Center(
                          child: Text(
                            'Verify Your Information',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: 'Username',
                          controller: TextEditingController(
                            text: candidate.fullName ?? '',
                          ),
                          onChanged: null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Email',
                          controller: TextEditingController(
                            text: candidate.email ?? '',
                          ),
                          onChanged: null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Password',
                          controller: TextEditingController(
                            text: candidate.password ?? '',
                          ),
                          onChanged: null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Personal Address',
                          controller: TextEditingController(
                            text: candidate.personalAddress ?? '',
                          ),
                          onChanged: null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Personal Address (Optional)',
                          controller: TextEditingController(
                            text: candidate.personalAddressOptional ?? '',
                          ),
                          onChanged: null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'User Phone number',
                          controller: TextEditingController(
                            text: candidate.phoneNumber ?? '',
                          ),
                          onChanged: null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'State',
                          controller: TextEditingController(
                            text: candidate.state ?? '',
                          ),
                          onChanged: null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'City',
                                controller: TextEditingController(
                                  text: candidate.city ?? '',
                                ),
                                onChanged: null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomTextField(
                                label: 'Zip code',
                                controller: TextEditingController(
                                  text: candidate.zipCode ?? '',
                                ),
                                onChanged: null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32.0),
                        CustomMainButton(
                          text: 'Next',
                          onPressed: () async {
                            final url = Uri.parse(
                              'https://ovion-rest.azurewebsites.net/api/Applicants/Signup',
                            );
                            final candidate = CandidateData();
                            final headers = {
                              'accept': '*/*',
                              'Content-Type': 'application/json-patch+json',
                            };
                            final body = {
                              "userName": candidate.fullName ?? '',
                              "email": candidate.email ?? '',
                              "password": candidate.password ?? '',
                              "addressOne": candidate.personalAddress ?? '',
                              "addressTwo":
                                  candidate.personalAddressOptional ?? '',
                              "phoneNumber": (candidate.phoneNumber ?? '')
                                  .toString(),
                              "city": (candidate.cityCode ?? '').toString(),
                              "state": candidate.stateCode ?? '',
                              "zipCode": (candidate.zipCode ?? '').toString(),
                              "isOver18": true,
                              "isCitizen": true,
                              "isAcceptedTerminus": true,
                              "isAcceptedConditions": true,
                              "employmentInterests": {
                                "typesWork": candidate.jobTypeOfInterestIndexes,
                                "availability":
                                    candidate.workAvailabilityIndexes,
                                "physicalCapabilities": [
                                  candidate.physicalRequirementsIndex,
                                ],
                              },
                            };
                            try {
                              final response = await http.post(
                                url,
                                headers: headers,
                                body: jsonEncode(body),
                              );
                              if (!context.mounted) return;
                              if (response.statusCode == 200 ||
                                  response.statusCode == 201) {
                                showDialog(
                                  context: context,
                                  builder: (c) => CustomAlertDialog(
                                    title: 'Thanks for registering!',
                                    message:
                                        'Your account has been created. Please check your email and click the verification link to activate it.',
                                    okText: 'Next',
                                    onOk: () {
                                      Navigator.of(c).pop();
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        '/login',
                                        (route) => false,
                                      );
                                    },
                                    icon: Icons.check_circle,
                                    iconColor: Colors.green,
                                  ),
                                );
                              } else {
                                showDialog(
                                  context: context,
                                  builder: (c) => AlertDialog(
                                    title: const Text('Error'),
                                    content: Text(
                                      'Error registering  : ${response.statusCode} ${response.reasonPhrase}\n\n${response.body}',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(c).pop(),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                showDialog(
                                  context: context,
                                  builder: (c) => AlertDialog(
                                    title: const Text('Connection error'),
                                    content: Text('Could not connect: $e'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(c).pop(),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        const SizedBox(height: 32.0),
                        Center(
                          child: RichText(
                            text: TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'Company ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.0,
                                  ),
                                ),
                                const TextSpan(
                                  text: 'Information',
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 218, 108, 33),
                                    fontSize: 16.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
