import 'package:flutter/material.dart';
import '../../../../providers/usuario_provider.dart';
import 'package:provider/provider.dart';
import '../../../../widgets/custom_alert_dialog.dart';

class ClientNavigationDrawer extends StatelessWidget {
  final Function(String) onMenuTap;

  const ClientNavigationDrawer({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(
          0xFF1C1A1B,
        ), // Dark background matching the app theme
        child: Column(
          children: [
            const SizedBox(height: 40),
            // Header with Logo and Close button logic if needed (usually drawer overlays, so X closes it)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 20.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/splash_logo_ovion.png', // Assuming this is the Ovion logo
                    height: 40,
                    errorBuilder: (ctx, error, stackTrace) => const Text(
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
            _buildMenuItem(context, Icons.work, 'Vacancies'),
            _buildMenuItem(context, Icons.apartment, 'Projects'),
            _buildMenuItem(context, Icons.supervisor_account, 'Supervisors'),
            _buildMenuItem(context, Icons.person_search, 'Employees'),
            _buildMenuItem(context, Icons.settings, 'Settings'),
            _buildMenuItem(context, Icons.bar_chart, 'Work Report'),
            _buildMenuItem(context, Icons.groups, 'Team'),
            const Spacer(),
            // Logout option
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
          Navigator.of(context).pop(); // Close drawer
          onMenuTap(title);
        }
      },
    );
  }
}
