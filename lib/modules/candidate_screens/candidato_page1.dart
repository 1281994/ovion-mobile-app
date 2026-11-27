import 'package:flutter/material.dart';
import '../../../widgets/custom_main_button.dart';
import '../../../models/candidate_data.dart';
import '../../../widgets/progress_bar_steps.dart';
import '../../../widgets/custom_alert_dialog.dart';

class CandidatoPage1 extends StatefulWidget {
  const CandidatoPage1({super.key});

  @override
  State<CandidatoPage1> createState() => _CandidatoPage1State();
}

class _CandidatoPage1State extends State<CandidatoPage1> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showErrorBorderName = false;
  bool _showErrorBorderEmail = false;
  bool _showErrorBorderPassword = false;
  bool _isOver18 = false;
  bool _showErrorOver18 = false;
  bool _isCitizen = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r"^[a-zA-Z0-9.!#\$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*",
    );
    return emailRegex.hasMatch(email);
  }

  void _next() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _showErrorBorderName = name.isEmpty || name.length < 8;
      _showErrorBorderEmail = email.isEmpty || !_isValidEmail(email);
      _showErrorBorderPassword = password.isEmpty || password.length < 8;
      // Ya no se valida _isOver18 ni _isCitizen como obligatorios
      _showErrorOver18 = false;
    });

    final hasError =
        _showErrorBorderName ||
        _showErrorBorderEmail ||
        _showErrorBorderPassword;

    if (hasError) {
      String errorMsg = '';
      if (_showErrorBorderName) {
        errorMsg +=
            'A minimum of 8 characters is required for the full name.\n';
      }
      if (_showErrorBorderEmail && email.isNotEmpty && !_isValidEmail(email)) {
        errorMsg += 'The email address is not in a valid format.\n';
      }
      if (_showErrorBorderPassword) {
        errorMsg += 'A minimum of 8 characters is required for the password.\n';
      }
      if (errorMsg.isEmpty) {
        errorMsg = 'Please fill in all required fields correctly.';
      }

      showDialog(
        context: context,
        builder: (context) => CustomAlertDialog(
          title: 'WARNING',
          message: errorMsg,
          okText: 'OK',
          iconColor: Colors.red,
          onOk: () => Navigator.pop(context),
        ),
      );
      return;
    }

    final candidate = CandidateData();
    candidate.fullName = name;
    candidate.email = email;
    candidate.password = password;
    // Guardar los valores de los checkboxes
    candidate.isCitizen = _isCitizen;
    candidate.isOver18 = _isOver18;

    Navigator.pushReplacementNamed(context, '/candidato-page2');
  }

  Widget buildTextField(
    String label, {
    bool isPassword = false,
    TextEditingController? controller,
    bool showErrorBorder = false,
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
          obscureText: isPassword,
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
                color: showErrorBorder ? Colors.red : Colors.orange,
                width: showErrorBorder ? 2 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: showErrorBorder ? Colors.red : Colors.orange,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/sign-up',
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
                      '/sign-up',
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
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161616),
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
                        color: Color.fromARGB(66, 63, 55, 55),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ProgressBarSteps(currentStep: 1),
                        const SizedBox(height: 5.0),
                        const Center(
                          child: Text(
                            "Let's start with your\ndetails to log in",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24.0),
                        buildTextField(
                          'Full name',
                          controller: _nameController,
                          showErrorBorder: _showErrorBorderName,
                          onChanged: (_) {
                            if (_showErrorBorderName) {
                              setState(() => _showErrorBorderName = false);
                            }
                          },
                        ),
                        const SizedBox(height: 15),
                        buildTextField(
                          'Email',
                          controller: _emailController,
                          showErrorBorder: _showErrorBorderEmail,
                          onChanged: (_) {
                            if (_showErrorBorderEmail) {
                              setState(() => _showErrorBorderEmail = false);
                            }
                          },
                        ),
                        const SizedBox(height: 15),
                        buildTextField(
                          'Password',
                          isPassword: true,
                          controller: _passwordController,
                          showErrorBorder: _showErrorBorderPassword,
                          onChanged: (_) {
                            if (_showErrorBorderPassword) {
                              setState(() => _showErrorBorderPassword = false);
                            }
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Checkbox(
                              value: _isCitizen,
                              onChanged: (val) {
                                setState(() {
                                  _isCitizen = val ?? false;
                                });
                              },
                              side: const BorderSide(color: Colors.white),
                            ),
                            const Text(
                              "Are you a U.S. Citizen?",
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Checkbox(
                              value: _isOver18,
                              onChanged: (val) {
                                setState(() {
                                  _isOver18 = val ?? false;
                                  if (_showErrorOver18 && _isOver18) {
                                    _showErrorOver18 = false;
                                  }
                                });
                              },
                              side: BorderSide(
                                color: _showErrorOver18
                                    ? Colors.red
                                    : Colors.white,
                              ),
                            ),
                            const Text(
                              "Are you over 18?",
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Center(
                          child: Text(
                            "This question is optional. It is asked because some positions may have specific requirements",
                            style: TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        // Ya no se muestra error si no se marca "Are you over 18?"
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
                                    color: Color(0xFFDA6C21),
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
          ),
        ),
      ),
    );
  }
}
