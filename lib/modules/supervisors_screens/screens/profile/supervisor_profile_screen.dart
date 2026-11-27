import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/location_state_city_service.dart';
import '../../../../services/job_category_service.dart';
import 'supervisor_delete_account_info_screen.dart';

class SupervisorProfileScreen extends StatefulWidget {
  const SupervisorProfileScreen({super.key});

  @override
  State<SupervisorProfileScreen> createState() =>
      _SupervisorProfileScreenState();
}

class _SupervisorProfileScreenState extends State<SupervisorProfileScreen> {
  Map<String, dynamic>? _profile;
  List<StateModel> _states = [];
  final List<CityModel> _cities = [];
  List<JobCategory> _sectors = [];

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // 1. Fetch Catalogs first
      await _fetchCatalogs();

      // 2. Fetch Profile
      await _fetchProfile();

      // 3. Load cities for relevant states (Personal & Enterprise)
      if (_profile != null) {
        final Set<String> statesToLoad = {};

        // Personal State
        if (_profile!['state'] != null) {
          statesToLoad.add(_profile!['state'].toString());
        }

        // Enterprise State
        if (_profile!['enterprise'] != null &&
            _profile!['enterprise']['state'] != null) {
          statesToLoad.add(_profile!['enterprise']['state'].toString());
        }

        for (var code in statesToLoad) {
          if (code.isNotEmpty) {
            await _fetchCities(code);
          }
        }
      }
    } catch (e) {
      if (mounted && _profile == null) {
        setState(() {
          _error = 'Error initializing data: $e';
          _loading = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _fetchCatalogs() async {
    try {
      final results = await Future.wait([
        LocationService.fetchStates(),
        JobCategoryService.fetchJobCategories(),
      ]);
      if (mounted) {
        setState(() {
          _states = results[0] as List<StateModel>;
          _sectors = results[1] as List<JobCategory>;
        });
      }
    } catch (e) {
      // debugPrint("Error fetching catalogs: $e");
    }
  }

  Future<void> _fetchCities(String stateCode) async {
    try {
      final cities = await LocationService.fetchCitiesByState(stateCode);
      if (mounted) {
        setState(() {
          // Add to existing list instead of overwriting, to support multiple states
          _cities.addAll(cities);
        });
      }
    } catch (e) {
      // debugPrint("Error fetching cities for $stateCode: $e");
    }
  }

  Future<void> _fetchProfile() async {
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token;

    if (token == null) {
      throw Exception('No authentication token found.');
    }

    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Auth/GetProfile',
    );
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      if (mounted) {
        _profile = json.decode(response.body);
      }
    } else {
      throw Exception('Error loading profile: ${response.statusCode}');
    }
  }

  // Helpers for display names
  String _getStateName(String? code) {
    if (code == null || code.isEmpty) return 'N/A';
    final state = _states.firstWhere(
      (s) => s.code == code,
      orElse: () => StateModel(name: '', code: ''),
    );
    return state.name.isNotEmpty ? state.name : code;
  }

  String _getCityName(String? cityValue) {
    if (cityValue == null || cityValue.isEmpty) return 'N/A';
    // Try to parse as ID
    final cityId = int.tryParse(cityValue);
    if (cityId != null && _cities.isNotEmpty) {
      final city = _cities.firstWhere(
        (c) => c.id == cityId,
        orElse: () => CityModel(id: -1, name: ''),
      );
      return city.name.isNotEmpty ? city.name : cityValue;
    }
    return cityValue; // Return raw if not an ID or not found
  }

  String _getSectorName(dynamic sectorValue) {
    if (sectorValue == null) return 'N/A';
    String strVal = sectorValue.toString();
    // Handle "[1]" format
    strVal = strVal.replaceAll('[', '').replaceAll(']', '');
    final sectorId = int.tryParse(strVal);

    if (sectorId != null && _sectors.isNotEmpty) {
      final sector = _sectors.firstWhere(
        (s) => s.id == sectorId,
        orElse: () => JobCategory(id: -1, name: ''),
      );
      return sector.name.isNotEmpty ? sector.name : sectorValue.toString();
    }
    return sectorValue.toString();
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
            (value.isEmpty) ? 'N/A' : value,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF47721)),
            )
          : _error != null
          ? Center(
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            )
          : _profile == null
          ? const Center(
              child: Text(
                'No profile data',
                style: TextStyle(color: Colors.white),
              ),
            )
          : SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.all(16),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header (Avatar + Name)
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 44,
                            backgroundColor: const Color(0xFFF47721),
                            child: const Icon(
                              Icons.person,
                              size: 54,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            _profile!['userName'] ?? 'User',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF47721),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _profile!['email'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Personal Details
                    _buildSectionHeader(
                      'Personal Details',
                      Icons.person_outline,
                    ),
                    _buildRow('Phone Number', _profile!['phoneNumber'] ?? ''),
                    _buildRow('Address', _profile!['addressOne'] ?? ''),
                    if (_profile!['addressTwo'] != null &&
                        _profile!['addressTwo'].toString().isNotEmpty)
                      _buildRow('Address 2', _profile!['addressTwo'] ?? ''),

                    // Use Helpers for City and State
                    _buildRow(
                      'City',
                      _getCityName(_profile!['city']?.toString()),
                    ),
                    _buildRow(
                      'State',
                      _getStateName(_profile!['state']?.toString()),
                    ),

                    _buildRow('Zip Code', _profile!['zipCode'] ?? ''),
                    // Booleans
                    _buildRow(
                      'Over 18',
                      (_profile!['isOver18'] == true) ? 'Yes' : 'No',
                    ),
                    _buildRow(
                      'Citizen',
                      (_profile!['isCitizen'] == true) ? 'Yes' : 'No',
                    ),

                    // Employment Interests
                    if (_profile!['employmentInterests'] != null)
                      _buildEmploymentInterests(
                        _profile!['employmentInterests'],
                      ),

                    // Enterprise Details
                    if (_profile!['enterprise'] != null) ...[
                      const SizedBox(height: 20),
                      _buildSectionHeader(
                        'Company Information',
                        Icons.business,
                      ),
                      _buildRow(
                        'Company Name',
                        _profile!['enterprise']['name'] ?? '',
                      ),
                      _buildRow(
                        'Address',
                        _profile!['enterprise']['address'] ?? '',
                      ),

                      // Use Helpers for Enterprise City/State
                      _buildRow(
                        'City',
                        _getCityName(
                          _profile!['enterprise']['city']?.toString(),
                        ),
                      ),
                      _buildRow(
                        'State',
                        _getStateName(
                          _profile!['enterprise']['state']?.toString(),
                        ),
                      ),

                      _buildRow(
                        'Number of Employees',
                        _profile!['enterprise']['numberemployees']
                                ?.toString() ??
                            '',
                      ),
                      _buildRow(
                        'Reason',
                        _profile!['enterprise']['reason'] ?? '',
                      ),

                      // Helper for Sector
                      _buildRow(
                        'Sector',
                        _getSectorName(_profile!['enterprise']['sector']),
                      ),
                    ],
                    const SizedBox(height: 24),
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
                                context
                                    .read<UsuarioProvider>()
                                    .usuario
                                    ?.token ??
                                '';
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
                                builder: (_) =>
                                    const SupervisorDeleteAccountInfoScreen(),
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
                    const SizedBox(height: 16),
                  ],
                ),
              ),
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
