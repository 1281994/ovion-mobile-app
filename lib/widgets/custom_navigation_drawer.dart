import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../providers/usuario_provider.dart';
import 'custom_alert_dialog.dart';

class CustomNavigationDrawer extends StatefulWidget {
  final String? userName;
  final String? userEmail;
  final String? avatarUrl;
  final Function(String)? onMenuTap;

  const CustomNavigationDrawer({
    super.key,
    this.userName,
    this.userEmail,
    this.avatarUrl,
    this.onMenuTap,
  });

  /// Limpia la caché del perfil del candidato (p. ej. tras borrar cuenta o cerrar sesión).
  static void clearApplicantProfileCache() {
    _CustomNavigationDrawerState.clearApplicantProfileCache();
  }

  @override
  State<CustomNavigationDrawer> createState() => _CustomNavigationDrawerState();
}

class _CustomNavigationDrawerState extends State<CustomNavigationDrawer> {
  // Cache por sesión/usuario (evita re-fetch al abrir el menú)
  static Map<String, dynamic>? _cachedProfile;
  static String? _cachedForUserId;

  static void clearApplicantProfileCache() {
    _cachedProfile = null;
    _cachedForUserId = null;
  }

  late final Future<Map<String, dynamic>?> _profileFuture;

  @override
  void initState() {
    super.initState();
    final usuarioProv = context.read<UsuarioProvider>();
    final userId = usuarioProv.usuario?.id ?? '';
    final token = usuarioProv.usuario?.token ?? '';
    _profileFuture = _getProfileFuture(userId: userId, token: token);
  }

  Future<Map<String, dynamic>?> _getProfileFuture({
    required String userId,
    required String token,
  }) {
    if (_cachedProfile != null && _cachedForUserId == userId) {
      return Future.value(_cachedProfile);
    }
    if (userId.isEmpty || token.isEmpty) {
      return Future.value(null);
    }
    return _fetchApplicantProfile(userId: userId, token: token).then((data) {
      if (data != null) {
        _cachedProfile = data;
        _cachedForUserId = userId;
      }
      return data;
    });
  }

  Future<Map<String, dynamic>?> _fetchApplicantProfile({
    required String userId,
    required String token,
  }) async {
    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Applicants/GetProfile?userId=$userId',
    );
    final resp = await http.get(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (resp.statusCode == 200 && resp.body.isNotEmpty) {
      return json.decode(resp.body) as Map<String, dynamic>;
    }
    return null;
  }

  String _initialFrom(String? name) {
    final n = (name ?? '').trim();
    return n.isNotEmpty ? n.substring(0, 1).toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFF1C1A1B),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFFDA6C21)),
              child: FutureBuilder<Map<String, dynamic>?>(
                future: _profileFuture,
                builder: (context, snapshot) {
                  final loading =
                      snapshot.connectionState == ConnectionState.waiting;
                  final data = snapshot.data ?? _cachedProfile;
                  final userName = (data?['userName'] ?? widget.userName ?? '')
                      .toString()
                      .trim();
                  final email = (data?['email'] ?? widget.userEmail ?? '')
                      .toString()
                      .trim();
                  final initial = _initialFrom(userName);

                  if (loading && data == null) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        height: 32,
                        width: 32,
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar: borde blanco, fondo transparente, inicial
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.transparent,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            _buildMenuItem(Icons.home, 'Home', () {
              Navigator.of(context).pop();
              widget.onMenuTap?.call('Home');
            }),
            _buildMenuItem(Icons.work, 'Vacancies', () {
              Navigator.of(context).pop();
              widget.onMenuTap?.call('Vacancies');
            }),
            _buildMenuItem(Icons.description, 'Documents', () {
              Navigator.of(context).pop();
              widget.onMenuTap?.call('Documents');
            }),
            _buildMenuItem(Icons.person, 'Profile', () {
              Navigator.of(context).pop();
              widget.onMenuTap?.call('Profile');
            }),
            _buildMenuItem(Icons.business_center, 'Work Experience', () {
              Navigator.of(context).pop();
              widget.onMenuTap?.call('Work Experience');
            }),
            _buildMenuItem(Icons.assignment_turned_in, 'Job Applications', () {
              Navigator.of(context).pop();
              widget.onMenuTap?.call('Job Applications');
            }),
            _buildMenuItem(Icons.notifications_active, 'Job Alerts', () {
              Navigator.of(context).pop();
              widget.onMenuTap?.call('Job Alerts'); // carga en el contenedor
            }),
            const Divider(color: Colors.white24),
            _buildMenuItem(Icons.logout, 'Log out', () async {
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
              if (!context.mounted) return;
              if (shouldLogout == true) {
                context.read<UsuarioProvider>().clearUsuario();
                CustomNavigationDrawer.clearApplicantProfileCache();
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            }, isLogout: true),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isLogout = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        width: 200,
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFDA6C21),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
