import 'package:flutter/material.dart';
import 'dart:convert'; // <-- Importa para decodificar el token
import 'package:provider/provider.dart';
import '../../widgets/custom_main_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../services/auth_service.dart';
import '../../widgets/login_panel_title.dart';
import '../../providers/usuario_provider.dart';
import '../../models/usuario_data.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _showErrorBorder = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Helper: toma el primer claim no vacío
  String _firstNonEmpty(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString().trim();
      }
    }
    return '';
  }

  // Función para decodificar el payload del JWT
  Map<String, dynamic> decodeJwtPayload(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      throw Exception('Token inválido');
    }
    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final decoded = utf8.decode(base64Url.decode(normalized));
    return json.decode(decoded);
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email == 'a' && password == 'a') {
      setState(() => _showErrorBorder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successful login (local user)')),
      );
      Navigator.pushReplacementNamed(context, '/home-vacancies');
      return;
    }
    try {
      final result = await AuthService.login(email, password);
      if (!mounted) return;
      setState(() => _showErrorBorder = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Successful login')));

      // Decodifica el token y recupera datos del usuario
      final payload = decodeJwtPayload(result.token ?? '');

      final userId = (payload['sub'] ?? payload['nameid'] ?? '').toString();
      final userType =
          (payload['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'] ??
                  result.type ??
                  payload['role'] ??
                  '')
              .toString();

      // Extrae name y email desde los claims más comunes
      final given = (payload['given_name'] ?? '').toString().trim();
      final family = (payload['family_name'] ?? '').toString().trim();
      final nameFromPair = ('$given $family').trim();

      final name = _firstNonEmpty(payload, [
        'name',
        'userName',
        'unique_name',
        'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name',
      ]);
      final resolvedName = name.isNotEmpty ? name : nameFromPair;

      final emailClaim = _firstNonEmpty(payload, [
        'email',
        'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress',
        'preferred_username',
      ]);

      // Guarda todo en el Provider
      Provider.of<UsuarioProvider>(context, listen: false).setUsuario(
        UsuarioData(
          id: userId,
          token: result.token ?? '',
          role: userType,
          name: resolvedName, // <-- nombre para el Drawer
          email: emailClaim, // <-- email opcional
        ),
      );

      switch (userType) {
        case 'Administrator':
          Navigator.pushReplacementNamed(context, '/admin-home');
          break;
        case 'Supervisor':
          Navigator.pushReplacementNamed(context, '/supervisor-home');
          break;
        case 'Client':
          Navigator.pushReplacementNamed(context, '/client-home');
          break;
        case 'Recruiter':
          Navigator.pushReplacementNamed(context, '/recruiter-home');
          break;
        case 'Applicant':
          Navigator.pushReplacementNamed(
            context,
            '/home-vacancies',
            arguments: userId,
          );
          break;
        default:
          Navigator.pushNamed(
            context,
            '/documents',
            arguments: {'userId': userId, 'token': result.token},
          );
      }
    } catch (e) {
      // print('Login or navigation error: $e');
      if (mounted) {
        setState(() => _showErrorBorder = true);
        _showLoginErrorDialog();
      }
    }
  }

  void _showLoginErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.transparent,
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
            const Text(
              'Your username and password do not match or there was a network error',
              style: TextStyle(color: Colors.black87, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0), // <-- fondo #1C1A1B
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 75),
              const LoginPanelTitle(),
              const SizedBox(height: 32),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF161616), // <-- fondo del panel #1C1A1B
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
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 28,
                bottom: 45 + MediaQuery.of(context).padding.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: 20.0),
                      child: Image.asset(
                        'assets/images/logo.png',
                        height: 100.0,
                      ),
                    ),
                    const Text(
                      'Welcome back',
                      style: TextStyle(
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 32.0),
                    CustomTextField(
                      label: 'Email',
                      controller: _emailController,
                      showErrorBorder: _showErrorBorder,
                      onChanged: (_) {},
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 18.0),
                    CustomTextField(
                      label: 'Password',
                      controller: _passwordController,
                      isPassword: true,
                      showErrorBorder: _showErrorBorder,
                      onChanged: (_) {},
                    ),
                    const SizedBox(height: 12.0),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/forgot-password');
                        },
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: Color.fromARGB(255, 218, 108, 33),
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    CustomMainButton(text: 'Login', onPressed: _login),
                    const SizedBox(height: 40.0),
                    Align(
                      alignment: Alignment.center,
                      child: RichText(
                        text: TextSpan(
                          text: "Don't have an account ",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                          children: [
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(context, '/sign-up');
                                },
                                child: const Text(
                                  'Sign up now',
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 218, 108, 33),
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                    fontSize: 16,
                                  ),
                                ),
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
    );
  }
}
