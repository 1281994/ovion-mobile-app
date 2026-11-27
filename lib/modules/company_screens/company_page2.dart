import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/company_provider.dart';
import '../../../widgets/custom_text_field_phone_number.dart';
import '../../../widgets/custom_main_button.dart';
import '../../../widgets/progress_bar_steps.dart';

class CompanyPage2 extends StatefulWidget {
  const CompanyPage2({super.key});

  @override
  State<CompanyPage2> createState() => _CompanyPage2State();
}

class _CompanyPage2State extends State<CompanyPage2> {
  final _fullNameController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _errFullName = false;
  bool _errPhoneNumber = false;
  bool _errEmail = false;
  bool _errPassword = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _next() {
    final fullName = _fullNameController.text.trim();
    final phoneNumber = _phoneNumberController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _errFullName =
          fullName.isEmpty || fullName.length < 8; // <-- validación agregada
      _errPhoneNumber = phoneNumber.isEmpty;
      _errEmail =
          email.isEmpty ||
          !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
      _errPassword = password.isEmpty || password.length < 6;
    });

    if (_errFullName || _errPhoneNumber || _errEmail || _errPassword) {
      showDialog(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.red, width: 3),
                ),
                child: const Center(
                  child: Icon(Icons.close, color: Colors.red, size: 40),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'WARNING',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                fullName.length < 8
                    ? 'Full Name must be at least 8 characters.'
                    : 'Please complete all required fields correctly.',
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(c),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 255, 115, 0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('OK'),
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }

    Provider.of<CompanyProvider>(context, listen: false).update(
      legalName: fullName,
      phoneNumber: phoneNumber,
      email: email,
      password: password,
    );

    Navigator.pushNamed(context, '/terms_conditions_company');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/company-page1',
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
                  // Header: contenedor con misma dimensión que el otro screen
                  GestureDetector(
                    onTap: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/company-page1',
                      (route) => false,
                    ),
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
                              currentStep: 2,
                              totalSteps: 3,
                            ),
                            const SizedBox(height: 20),
                            const Center(
                              child: Text(
                                "Enter the representative's information",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildTextField(
                              "Full Name",
                              controller: _fullNameController,
                              showError: _errFullName,
                              onChanged: (_) {
                                if (_errFullName) {
                                  setState(() => _errFullName = false);
                                }
                              },
                            ),
                            const SizedBox(height: 15),
                            CustomPhoneTextField(
                              controller: _phoneNumberController,
                              label: "Phone number",
                              hintText: '+1 (555) 223-4567',
                              showErrorBorder: _errPhoneNumber,
                              onChanged: (_) {
                                if (_errPhoneNumber) {
                                  setState(() => _errPhoneNumber = false);
                                }
                              },
                            ),
                            const SizedBox(height: 15),
                            _buildTextField(
                              "Email",
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              showError: _errEmail,
                              onChanged: (_) {
                                if (_errEmail) {
                                  setState(() => _errEmail = false);
                                }
                              },
                            ),
                            const SizedBox(height: 15),
                            _buildTextField(
                              "Password",
                              controller: _passwordController,
                              obscureText: true,
                              showError: _errPassword,
                              onChanged: (_) {
                                if (_errPassword) {
                                  setState(() => _errPassword = false);
                                }
                              },
                            ),
                            const SizedBox(height: 20),
                            CustomMainButton(text: 'Next', onPressed: _next),
                            const SizedBox(height: 20),
                            const Center(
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

  Widget _buildTextField(
    String label, {
    TextEditingController? controller,
    bool showError = false,
    TextInputType? keyboardType,
    bool obscureText = false,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: label,
            hintStyle: const TextStyle(color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF2C252F),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: showError ? Colors.red : Colors.orange,
                width: showError ? 2 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: showError ? Colors.red : Colors.orange,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            errorText: showError ? 'Mandatory field' : null,
          ),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
