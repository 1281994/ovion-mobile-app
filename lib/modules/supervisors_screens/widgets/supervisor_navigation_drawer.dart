import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../widgets/custom_alert_dialog.dart';

class SupervisorNavigationDrawer extends StatelessWidget {
  final Function(String) onMenuTap;

  const SupervisorNavigationDrawer({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFF1C1A1B),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 20.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/splash_logo_ovion.png',
                    height: 40,
                    errorBuilder: (context, error, stackTrace) => const Text(
                      'OVION',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildMenuItem(context, Icons.domain, 'Projects'),
            _buildMenuItem(context, Icons.work, 'Vacancies'),
            _buildMenuItem(context, Icons.receipt_long, 'Labor Hours Report'),
            const Spacer(),
            _buildMenuItem(context, Icons.logout, 'Log out', isLogout: true),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title, {
    bool isLogout = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
      onTap: () async {
        if (isLogout) {
          final shouldLogout = await showDialog<bool>(
            context: context,
            builder: (context) => const CustomAlertDialog(
              title: 'Log out',
              message: 'Are you sure you want to log out?',
              iconColor: Colors.red,
              buttonColor: Color(0xFFDA6C21),
              okText: 'Sign out',
              cancelText: 'Cancel',
              showCancel: true,
            ),
          );
          if (shouldLogout == true && context.mounted) {
            context.read<UsuarioProvider>().clearUsuario();
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil('/login', (route) => false);
          }
        } else {
          Navigator.of(context).pop();
          onMenuTap(title);
        }
      },
    );
  }
}
