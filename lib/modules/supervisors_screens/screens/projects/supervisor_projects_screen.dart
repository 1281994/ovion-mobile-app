import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marquee/marquee.dart';
import 'package:intl/intl.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../models/supervisor_project_model.dart';
import '../../../../services/supervisor_project_service.dart';
import '../../../../widgets/cards/folder_card.dart';
import 'supervisor_projects_details_screen.dart';

class SupervisorProjectsScreen extends StatefulWidget {
  const SupervisorProjectsScreen({super.key});

  @override
  State<SupervisorProjectsScreen> createState() => _SupervisorProjectsScreenState();
}

class _SupervisorProjectsScreenState extends State<SupervisorProjectsScreen> {
  List<SupervisorProject> _allProjects = [];
  List<SupervisorProject> _filteredProjects = [];
  bool _isLoading = false;

  // Filters
  String _selectedStatus = 'All Statuses';
  final TextEditingController _searchController = TextEditingController();
  final int _pageSize = 1000;

  List<String> get _statusOptions => ['All Statuses', 'Active', 'Deleted'];

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchProjects() async {
    setState(() => _isLoading = true);

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    final response = await SupervisorProjectService.getProjects(
      token: token,
      pageNumber: 1,
      pageSize: _pageSize,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.containsKey('data')) {
          final List<dynamic> data = response['data'];
          _allProjects = data.map((json) => SupervisorProject.fromJson(json)).toList();
          _filterProjects();
        }
      });
    }
  }

  void _filterProjects() {
    setState(() {
      _filteredProjects = _allProjects.where((p) {
        // Status Filter
        if (_selectedStatus != 'All Statuses') {
          final statusMap = {'Active': 1, 'Deleted': 3};
          if (p.status != statusMap[_selectedStatus]) return false;
        }

        // Search Filter
        if (_searchController.text.isNotEmpty) {
          final term = _searchController.text.toLowerCase();
          final name = p.name.toLowerCase();
          final enterprise = p.enterpriseName.toLowerCase();
          
          if (!name.contains(term) && !enterprise.contains(term)) {
            return false;
          }
        }

        return true;
      }).toList();
    });
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 1: return Colors.green; // Active
      case 2: return const Color(0xFF8E9092); // Inactive
      case 3: return Colors.red; // Deleted
      default: return Colors.grey;
    }
  }

  String _getStatusText(int status) {
    switch (status) {
      case 1: return 'Active';
      case 2: return 'Inactive';
      case 3: return 'Deleted';
      default: return 'Unknown';
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  Widget _buildMarqueeOrText(String text, TextStyle style) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final span = TextSpan(text: text, style: style);
        final tp = TextPainter(text: span, maxLines: 1, textDirection: ui.TextDirection.ltr);
        tp.layout(maxWidth: double.infinity);
        if (tp.width > constraints.maxWidth) {
          return Marquee(
            text: text,
            style: style,
            scrollAxis: Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            blankSpace: 20.0,
            velocity: 30.0,
            pauseAfterRound: const Duration(seconds: 2),
            startPadding: 0.0,
            accelerationDuration: const Duration(seconds: 1),
            accelerationCurve: Curves.linear,
            decelerationDuration: const Duration(milliseconds: 500),
            decelerationCurve: Curves.easeOut,
          );
        } else {
          return Text(text, style: style, maxLines: 1, overflow: TextOverflow.visible);
        }
      },
    );
  }

  Widget _buildDropdown(String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first, // Safe guard if value not in items
          isExpanded: true,
          dropdownColor: const Color(0xFF2C2C2C),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.orange),
          style: const TextStyle(color: Colors.white),
          onChanged: onChanged,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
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
          // Controls Area
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Dropdown
                _buildDropdown(_selectedStatus, _statusOptions, (val) {
                  setState(() {
                    _selectedStatus = val!;
                    _filterProjects();
                  });
                }),
                
                const SizedBox(height: 12),
                
                // Search Bar
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (_) => _filterProjects(),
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
          ),

          // List Area
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                : _filteredProjects.isEmpty
                    ? const Center(child: Text('No projects found', style: TextStyle(color: Colors.white)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredProjects.length,
                        itemBuilder: (context, index) {
                          final project = _filteredProjects[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: FolderCard(
                              height: 160,
                              contentTopOffset: 30, // Adjust for content
                              width: double.infinity,
                              folderColor: const Color(0xFFF07B1E), // Color Ovion
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SupervisorProjectsDetailsScreen(project: project),
                                  ),
                                );
                              },
                              content: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Left Column: Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // Name
                                          Row(
                                            children: [
                                              const Icon(Icons.assignment, size: 16, color: Colors.white),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: SizedBox(
                                                  height: 24,
                                                  child: _buildMarqueeOrText(
                                                    project.name,
                                                    const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          
                                          // Enterprise
                                          Row(
                                            children: [
                                              const Icon(Icons.business, size: 16, color: Colors.white),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  project.enterpriseName,
                                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          
                                          // Start Date
                                          Row(
                                            children: [
                                              const Icon(Icons.calendar_today, size: 16, color: Colors.white),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'Start: ${_formatDate(project.startDate)}',
                                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                                  maxLines: 1,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),

                                          // End Date
                                          Row(
                                            children: [
                                              const Icon(Icons.event, size: 16, color: Colors.white),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'End: ${_formatDate(project.endDate)}',
                                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                                  maxLines: 1,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    // Right Column: Status
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(project.status),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            _getStatusText(project.status),
                                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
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
