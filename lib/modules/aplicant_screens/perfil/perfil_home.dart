import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../providers/usuario_provider.dart';
import 'delete_account_info_screen.dart';
import 'perfil_update.dart'; // Importa la pantalla de actualización

class PerfilHomeScreen extends StatefulWidget {
  final String userId;
  final String? applicationId; // Make optional

  const PerfilHomeScreen({super.key, required this.userId, this.applicationId});

  @override
  State<PerfilHomeScreen> createState() => _PerfilHomeScreenState();
}

class _PerfilHomeScreenState extends State<PerfilHomeScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Use widget.userId
      final url = Uri.parse(
        'https://ovion-rest.azurewebsites.net/api/Applicants/GetProfile?userId=${widget.userId}',
      );
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          _profile = json.decode(response.body);
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error loading profile: ${response.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error loading profile';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              )
            : Column(
                children: [
                  const SizedBox(height: 20),
                  // Just show Profile content directly
                  if (_profile != null) Expanded(child: _buildProfileTab()),
                ],
              ),
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF231F20),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: const Color.fromARGB(255, 218, 108, 33),
                    child: const Icon(
                      Icons.person,
                      size: 54,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _profile!['userName'] ?? '',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF47721),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    _profile!['email'] ?? '',
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildSectionHeader('Personal Details', Icons.person),
            _buildRow('Address', _profile!['addressOne'] ?? ''),
            _buildRow('City', _profile!['city'] ?? ''),
            _buildRow('State', _profile!['state'] ?? ''),
            _buildRow('Zip Code', _profile!['zipCode'] ?? ''),
            _buildRow(
              'Over 18',
              (_profile!['isOver18'] ?? false) ? 'Yes' : 'No',
            ),
            _buildRow(
              'Citizen',
              (_profile!['isCitizen'] ?? false) ? 'Yes' : 'No',
            ),
            const SizedBox(height: 20),
            _buildSectionHeader('Employment Interests', Icons.work),
            if (_profile!['employmentInterests'] != null)
              _buildEmploymentInterests(_profile!['employmentInterests']),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: CustomMainButton(
                text: 'Update',
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PerfilUpdateScreen(initialData: _profile),
                    ),
                  );
                  if (result == true) {
                    await _fetchProfile();
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    final token =
                        context.read<UsuarioProvider>().usuario?.token ?? '';
                    if (token.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No active session. Please log in again.',
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const DeleteAccountInfoScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Delete Account',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: const Color.fromARGB(255, 218, 108, 33),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 15, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Container(
            height: 1,
            color: Colors.white24,
            margin: const EdgeInsets.only(top: 4),
          ),
        ],
      ),
    );
  }

  Widget _buildEmploymentInterests(Map<String, dynamic> interests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (interests['typesWork'] != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Job Categories',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8.0,
                  children: (interests['typesWork'] as List)
                      .map(
                        (e) => ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF47721),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                          ),
                          child: Text(e['name']),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 1,
                  color: Colors.white24,
                  margin: const EdgeInsets.only(top: 4),
                ),
              ],
            ),
          ),
        if (interests['availability'] != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Availability',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8.0,
                  children: (interests['availability'] as List)
                      .map(
                        (e) => OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B5E20),
                            foregroundColor: Colors.white,
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                          ),
                          child: Text(e['name']),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 1,
                  color: Colors.white24,
                  margin: const EdgeInsets.only(top: 4),
                ),
              ],
            ),
          ),
        if (interests['physicalCapabilities'] != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Physical Capabilities',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8.0,
                  children: (interests['physicalCapabilities'] as List)
                      .map(
                        (e) => OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFF7B1FA2),
                            foregroundColor: Colors.white,
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                          ),
                          child: Text(e['name']),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class CustomMainButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CustomMainButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 218, 108, 33),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
