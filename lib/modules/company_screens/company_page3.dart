import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../providers/company_provider.dart';
import '../../../widgets/custom_info_field.dart';
import '../../../widgets/progress_bar_steps.dart';
import '../../../widgets/custom_main_button.dart';
import '../../../widgets/custom_alert_dialog.dart';
import '../../../routes/app_routes.dart';

class CompanyPage3 extends StatefulWidget {
  const CompanyPage3({super.key});

  @override
  State<CompanyPage3> createState() => _CompanyPage3State();
}

class _CompanyPage3State extends State<CompanyPage3> {
  bool _isLoading = false;

  Future<void> _register() async {
    final company = Provider.of<CompanyProvider>(
      context,
      listen: false,
    ).company;

    // Validar campos requeridos
    String missingField = '';
    if (company.name == null || company.name!.isEmpty) {
      missingField += '\n- Nombre de la empresa';
    }
    if (company.sectorIndex == null || company.sectorIndex! < 1) {
      missingField += '\n- Sector';
    }
    if (company.numberOfEmployeesValue == null ||
        company.numberOfEmployeesValue! < 10) {
      missingField += '\n- Número de empleados';
    }
    if (company.stateCode == null || company.stateCode!.isEmpty) {
      missingField += '\n- Estado';
    }
    if (company.cityCode == null || company.cityCode!.isEmpty) {
      missingField += '\n- Ciudad';
    }
    if (company.legalName == null || company.legalName!.isEmpty) {
      missingField += '\n- Nombre completo';
    }
    if (company.email == null || company.email!.isEmpty) {
      missingField += '\n- Email';
    }
    if (company.phoneNumber == null || company.phoneNumber!.isEmpty) {
      missingField += '\n- Teléfono';
    }
    if (company.password == null || company.password!.isEmpty) {
      missingField += '\n- Contraseña';
    }
    if (missingField.isNotEmpty) {
      // print('Error: Some required fields are empty');
      // print('Missing fields:' + missingField);
      _showErrorDialog(
        'Please complete the following required fields:$missingField',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Enterprise/Signup',
    );
    final headers = {
      'accept': '*/*',
      'Content-Type': 'application/json-patch+json',
    };

    // Usar el sectorIndex guardado en el provider
    final body = json.encode({
      'enterprise': {
        'name': company.name,
        'sector': [company.sectorIndex ?? 1], // Usar el índice entero
        'numberemployees':
            company.numberOfEmployeesValue ?? 10, // Usar el valor entero
        'state': company.stateCode,
        'city': company.cityCode,
        'reason': company.reason ?? 'reason not described',
        'isAcceptedTerminus': true, // Valor por defecto
        'isAcceptedConditions': true, // Valor por defecto
      },
      'user': {
        'userName': company.legalName,
        'email': company.email,
        'phoneNumber': company.phoneNumber,
        'password': company.password,
      },
    });
    // print('Request enviado a Signup:');
    // print(body);

    try {
      final response = await http.post(url, headers: headers, body: body);
      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        showDialog(
          context: context,
          builder: (c) => CustomAlertDialog(
            title: 'Thanks for registering!',
            message: 'Your account has been created. Please check your email and click the verification link to activate it.',
            okText: 'Next',
            onOk: () {
              if (c.mounted) {
                Navigator.of(c).pop();
              }
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              }
            },
            icon: Icons.check_circle, // <-- Mostrará el check verde
            iconColor: Colors.green,
          ),
        );
      } else {
        _showErrorDialog(
          'Error registering: ${response.statusCode} ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      _showErrorDialog('Connection error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (c) => CustomAlertDialog(title: 'WARNING', message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final company = Provider.of<CompanyProvider>(context).company;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/terms_conditions_company',
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (_, _) {
              return Column(
                children: [
                  const SizedBox(height: 20),
                  const SizedBox(height: 20),
                  // Reemplazo del botón circular por un contenedor con flecha dentro.
                  // Mantiene las mismas dimensiones que los otros headers (margin horizontal 30, height 55).
                  GestureDetector(
                    onTap: () {
                      // misma acción que tenía el botón circular original
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/terms_conditions_company',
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
                                'Sign up company',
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
                  const SizedBox(height: 30),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161616),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                          topRight: Radius.circular(18),
                          bottomLeft: Radius.circular(15),
                          bottomRight: Radius.circular(15),
                        ),
                        border: const Border(
                          top: BorderSide(color: Colors.orange, width: 3),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const ProgressBarSteps(
                              currentStep: 3,
                              totalSteps: 3,
                            ),
                            const SizedBox(height: 20),
                            const Center(
                              child: Text(
                                "Confirm your company registration",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            CustomInfoField(
                              label: 'Company name',
                              value: company.name,
                            ),
                            CustomInfoField(
                              label: 'Select the number of employees',
                              value: company.numberOfEmployees,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomInfoField(
                                    label: 'State',
                                    value: company.state,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: CustomInfoField(
                                    label: 'City',
                                    value: company.city,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            CustomInfoField(
                              label: 'Full name',
                              value: company.legalName,
                            ),
                            CustomInfoField(
                              label: 'User Phone number',
                              value: company.phoneNumber,
                            ),
                            CustomInfoField(
                              label: 'Email',
                              value: company.email,
                            ),
                            _PasswordSummaryField(password: company.password),
                            const SizedBox(height: 20),
                            CustomMainButton(
                              text: _isLoading ? 'Registering...' : 'Register',
                              onPressed: _isLoading ? null : _register,
                            ),
                            const SizedBox(height: 20),
                            Center(
                              child: Text.rich(
                                TextSpan(
                                  text: "Company ",
                                  style: TextStyle(color: Colors.white),
                                  children: [
                                    TextSpan(
                                      text: "Information",
                                      style: TextStyle(
                                        color: Color.fromARGB(
                                          255,
                                          218,
                                          108,
                                          33,
                                        ),
                                        decoration: TextDecoration.underline,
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
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PasswordSummaryField extends StatefulWidget {
  final String? password;
  const _PasswordSummaryField({required this.password});

  @override
  State<_PasswordSummaryField> createState() => _PasswordSummaryFieldState();
}

class _PasswordSummaryFieldState extends State<_PasswordSummaryField> {
  bool _obscure = true;

  void _toggleObscure() {
    setState(() {
      _obscure = !_obscure;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Password',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: TextEditingController(text: widget.password ?? ''),
          readOnly: true,
          obscureText: _obscure,
          style: const TextStyle(color: Colors.white70),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF2C252F),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 1),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscure ? Icons.visibility_off : Icons.visibility,
                color: Colors.white70,
              ),
              onPressed: _toggleObscure,
            ),
          ),
        ),
      ],
    );
  }
}
