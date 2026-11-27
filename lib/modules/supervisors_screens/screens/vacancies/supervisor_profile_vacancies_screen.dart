import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart'; // Import url_launcher
import '../../../../providers/usuario_provider.dart';
import '../../../../widgets/pdf_viewer_screen.dart'; // Import PdfViewerScreen
import 'supervisor_worked_hours_calendar_screen.dart';
import 'supervisor_employment_history_screen.dart';

class SupervisorProfileVacanciesScreen extends StatefulWidget {
  final String userId;
  final String applicationId;
  final String? hireId;

  const SupervisorProfileVacanciesScreen({
    super.key,
    required this.userId,
    required this.applicationId,
    this.hireId,
  });

  @override
  State<SupervisorProfileVacanciesScreen> createState() =>
      _SupervisorProfileVacanciesScreenState();
}

class _SupervisorProfileVacanciesScreenState
    extends State<SupervisorProfileVacanciesScreen> {
  Map<String, dynamic>? _profile;
  List<dynamic> _documents = [];
  bool _isLoading = true;
  bool _isDocsLoading = false;
  String? _error;
  int _selectedTab = 0;

  final List<String> _tabs = [
    'Perfil',
    'Documentos',
    'Worked Hours',
    // 'Employment History'
  ];

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _fetchDocuments();
  }

  Future<void> _fetchProfile() async {
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    try {
      final url = Uri.parse(
        'https://ovion-rest.azurewebsites.net/api/Applicants/GetProfile?userId=${widget.userId}',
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
          setState(() {
            _profile = json.decode(response.body);
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _error = 'Error loading profile: ${response.statusCode}';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error loading profile: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchDocuments() async {
    setState(() => _isDocsLoading = true);
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    try {
      // Endpoint: /api/Applicants/{applicationId}/Users/{userId}/Documents
      final url = Uri.parse(
        'https://ovion-rest.azurewebsites.net/api/Applicants/${widget.applicationId}/Users/${widget.userId}/Documents',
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
          setState(() {
            _documents = json.decode(response.body) ?? [];
            _isDocsLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            // Just log/show error in documents tab? For now just stop loading.
            debugPrint('Error loading documents: ${response.statusCode}');
            _isDocsLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          debugPrint('Error loading documents: $e');
          _isDocsLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildCustomHeader(),
            const SizedBox(height: 20),
            _buildTabBar(),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFF47721),
                      ),
                    )
                  : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : _buildTabContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2C252F),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Perfil',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          CircleAvatar(
            backgroundColor: Colors.transparent,
            radius: 16,
            child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final isSelected = _selectedTab == index;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = index),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : const Color(0xFFF47721),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: Text(
                  _tabs[index],
                  style: TextStyle(
                    color: isSelected ? const Color(0xFFF47721) : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent() {
    if (_profile == null) return const SizedBox.shrink();

    switch (_selectedTab) {
      case 0:
        return _buildProfileTab();
      case 1:
        return _buildDocumentsTab();
      case 2:
        // Priority: Passed hireId > Profile hireId > UserId
        final String effectiveHireId =
            widget.hireId ??
            _profile?['hireId']?.toString() ??
            _profile?['id']?.toString() ??
            widget.userId;
        debugPrint('Using hireId for WorkedHours: $effectiveHireId');

        return SupervisorWorkedHoursCalendarScreen(
          userId: widget.userId,
          hireId: effectiveHireId,
        );
      case 3:
        return SupervisorEmploymentHistoryScreen(userId: widget.userId);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Header Info
          Row(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFFF47721),
                child: Icon(Icons.person, size: 40, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profile!['userName'] ?? 'Unknown',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _profile!['email'] ?? '',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    if (_profile!['phoneNumber'] != null)
                      Text(
                        _profile!['phoneNumber'],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Personal Details Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E), // Dark card
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personal Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Address:', _profile!['addressOne'] ?? ''),
                _buildDetailRow('City:', _profile!['city'] ?? ''),
                _buildDetailRow('State:', _profile!['state'] ?? ''),
                _buildDetailRow('Zip Code:', _profile!['zipCode'] ?? ''),
                _buildDetailRow(
                  'Over 18:',
                  (_profile!['isOver18'] == true) ? 'Yes' : 'No',
                ),
                _buildDetailRow(
                  'Citizen:',
                  (_profile!['isCitizen'] == true) ? 'Yes' : 'No',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Employment Interests Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E), // Dark card
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Employment Interests',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // Job Categories
                if (_profile!['employmentInterests']?['typesWork'] != null) ...[
                  const Text(
                    'Job Categories:',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        (_profile!['employmentInterests']['typesWork'] as List)
                            .map((item) {
                              return _buildChip(
                                item['name'],
                                const Color(0xFFF47721),
                              ); // Orange
                            })
                            .toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Availability
                if (_profile!['employmentInterests']?['availability'] !=
                    null) ...[
                  const Text(
                    'Availability:',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        (_profile!['employmentInterests']['availability']
                                as List)
                            .map((item) {
                              return _buildChip(
                                item['name'],
                                const Color(0xFF2E7D32),
                              ); // Green
                            })
                            .toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Physical Capabilities
                if (_profile!['employmentInterests']?['physicalCapabilities'] !=
                    null) ...[
                  const Text(
                    'Physical Capabilities:',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        (_profile!['employmentInterests']['physicalCapabilities']
                                as List)
                            .map((item) {
                              return _buildChip(
                                item['name'],
                                const Color(0xFF7B1FA2),
                              ); // Purple
                            })
                            .toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildDocumentsTab() {
    if (_isDocsLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFF47721)),
      );
    }

    if (_documents.isEmpty) {
      return const Center(
        child: Text(
          'No documents found.',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _documents.length,
      itemBuilder: (context, index) {
        final doc = _documents[index];
        // Mapping fields safely
        final name = doc['name'] ?? 'Unknown Document';
        final extension = (doc['extension'] ?? '').toString();
        final extLower = extension.toLowerCase();
        final nameLower = name.toString().toLowerCase();

        final isWord =
            extLower.contains('doc') ||
            nameLower.endsWith('.doc') ||
            nameLower.endsWith('.docx');
        final isPdf = extLower.contains('pdf') || nameLower.endsWith('.pdf');

        // Size and Date might not be pending on API, assuming placeholders if missing
        final size = doc['size'] ?? 'N/A'; // Mock or real if available
        final date =
            doc['createdOn'] ?? 'N/A'; // Assuming createdOn date exists

        // Icon logic
        IconData fileIcon = Icons.insert_drive_file;
        if (isWord) fileIcon = Icons.description;
        if (isPdf) fileIcon = Icons.picture_as_pdf;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tab
                  Container(
                    width: 120, // slightly wider to fit text
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF47721),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      doc['description'] ?? 'Document',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Body
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF47721),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                fileIcon,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.download,
                                color: Colors.white,
                              ),
                              onPressed: () async {
                                final userProv = Provider.of<UsuarioProvider>(
                                  context,
                                  listen: false,
                                );
                                final token = userProv.usuario?.token ?? '';

                                final docId =
                                    doc['documentId']?.toString() ??
                                    doc['id']?.toString() ??
                                    '';
                                if (docId.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Document ID not found'),
                                    ),
                                  );
                                  return;
                                }

                                final fileUrl =
                                    'https://ovion-documents-service.livelymoss-5dbc2da5.centralus.azurecontainerapps.io/documents/users/${widget.userId}/download/$docId';
                                debugPrint(
                                  'Opening Doc Code: $docId, URL: $fileUrl',
                                );

                                final headers = {
                                  'Authorization': 'Bearer $token',
                                };

                                if (isPdf) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PdfViewerScreen(
                                        url: fileUrl,
                                        fileName: name,
                                        headers: headers,
                                      ),
                                    ),
                                  );
                                } else {
                                  final uri = Uri.parse(fileUrl);
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(
                                      uri,
                                      mode: LaunchMode.externalApplication,
                                    );
                                  } else {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Could not launch URL'),
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$size · $extension',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              date,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            // const Icon(Icons.delete_outline, color: Colors.white), // Maybe hide delete for supervisor?
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget _buildPlaceholderTab(String title) {
  //   return Center(
  //     child: Text(
  //       '$title Screen\n(Coming Soon)',
  //       textAlign: TextAlign.center,
  //       style: const TextStyle(color: Colors.white54, fontSize: 16),
  //     ),
  //   );
  // }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
