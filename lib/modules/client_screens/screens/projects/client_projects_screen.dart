import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../widgets/cards/folder_card.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_project_service.dart';
import '../../../../models/client_project_model.dart';
import '../../../../routes/app_routes.dart';
import 'client_projects_add_project_screen.dart'; // Import Add Screen

class ClientProjectsScreen extends StatefulWidget {
  const ClientProjectsScreen({super.key});

  @override
  State<ClientProjectsScreen> createState() => _ClientProjectsScreenState();
}

class _ClientProjectsScreenState extends State<ClientProjectsScreen> {
  String? _selectedStatus = 'All Statuses';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  final List<String> _statusOptions = [
    'All Statuses',
    'Active',
    'Inactive',
    'Deleted',
  ];

  List<ClientProject> _projects = [];
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchProjects();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _fetchProjects() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null || token.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'User not authenticated.';
      });
      return;
    }

    // Call service
    // Note: If you want to support pagination, handle page parameters.
    // Here we fetch page 1 size 50 as a default to show data.
    final result = await ClientProjectService.getProjects(
      token: token,
      pageNumber: 1,
      pageSize: 100,
      searchQuery: _searchController.text,
      status: _selectedStatus == 'All Statuses' ? null : _selectedStatus,
    );

    setState(() {
      _isLoading = false;
      if (result != null) {
        _projects = result.data;
        // print removed
        // Optional: Filter locally if API doesn't support status param perfectly yet
        if (_selectedStatus == 'Active') {
          _projects = _projects
              .where((p) => p.status == 1)
              .toList(); // 1 is Active
        } else if (_selectedStatus == 'Inactive') {
          _projects = _projects
              .where((p) => p.status == 2)
              .toList(); // 2 is Inactive
        } else if (_selectedStatus == 'Deleted') {
          _projects = _projects
              .where((p) => p.status == 3)
              .toList(); // 3 is Deleted
        }

        // Local Filter by Name (fallback if API doesn't filter)
        if (_searchController.text.isNotEmpty) {
          final query = _searchController.text.toLowerCase();
          _projects = _projects
              .where((p) => p.name.toLowerCase().contains(query))
              .toList();
        }
      } else {
        _errorMessage = 'Failed to load projects.';
      }
    });
  }

  Color _getStatusColor(int status) {
    if (status == 1) return Colors.green;
    if (status == 2) return const Color(0xFF8E9092);
    if (status == 3) return Colors.red;
    return Colors.grey;
  }

  String _getStatusText(int status) {
    if (status == 1) return 'Active';
    if (status == 2) return 'Inactive';
    if (status == 3) return 'Deleted';
    return 'Unknown';
  }

  Widget _buildDropdown(
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF2C2C2C),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.orange),
          style: const TextStyle(color: Colors.white),
          onChanged: onChanged,
          items: items.map((String item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Header Area
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search projects...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: Colors.orange),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) {
                    _fetchProjects();
                  },
                ),
                const SizedBox(height: 12),

                // Filters Row (only Status for now, full width)
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: _buildDropdown(
                    _selectedStatus ?? 'All Statuses',
                    _statusOptions,
                    (val) {
                      setState(() {
                        _selectedStatus = val;
                        _fetchProjects();
                      });
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Add Project Button (Full Width)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final result = await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) =>
                            const ClientProjectsAddProjectScreen(),
                      );
                      if (result == true && mounted) {
                        _fetchProjects();
                      }
                    },
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text(
                      'Add Project',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE65100), // Keep orange
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Projects List
          if (_isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: Colors.orange),
              ),
            )
          else if (_errorMessage.isNotEmpty)
            Expanded(
              child: Center(
                child: Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            )
          else if (_projects.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'No projects found.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0,
                ),
                itemCount: _projects.length,
                itemBuilder: (context, index) {
                  final project = _projects[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: FolderCard(
                      width: double.infinity,
                      height: 170,
                      contentTopOffset: 40,
                      content: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // LEFT COLUMN: Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Project Name
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.folder,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          project.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  // Enterprise Name
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.business,
                                        size: 16,
                                        color: Colors.white70,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          project.enterpriseName,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // RIGHT COLUMN: Status
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(project.status),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _getStatusText(project.status),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      onTap: () async {
                        final result = await Navigator.pushNamed(
                          context,
                          AppRoutes.clientProjectDetails,
                          arguments: project,
                        );
                        if (result == true && mounted) {
                          _fetchProjects();
                        }
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
