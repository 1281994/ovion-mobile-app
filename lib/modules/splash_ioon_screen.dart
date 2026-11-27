import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/usuario_provider.dart';

class SplashIoonScreen extends StatefulWidget {
  const SplashIoonScreen({super.key});

  @override
  State<SplashIoonScreen> createState() => _SplashIoonScreenState();
}

class _SplashIoonScreenState extends State<SplashIoonScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();

    _checkSession();
  }

  Future<void> _checkSession() async {
    final usuarioProvider = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    );

    // Carga sesión guardada
    await usuarioProvider.loadUsuario();

    // Espera splash
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Si hay sesión activa
    if (usuarioProvider.isAuthenticated) {
      switch (usuarioProvider.role) {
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
          Navigator.pushReplacementNamed(context, '/home-vacancies');
          break;

        default:
          Navigator.pushReplacementNamed(context, '/login');
      }
    } else {
      // No hay sesión
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 22, 22, 22),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Image.asset(
              'assets/images/splash_logo_ovion.png',
              width: 200,
            ),
          ),
        ),
      ),
    );
  }
}
