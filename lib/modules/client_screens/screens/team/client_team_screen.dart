import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../models/client_project_model.dart';
import '../../../../services/client_team_service.dart';

class ClientTeamScreen extends StatefulWidget {
  const ClientTeamScreen({super.key});

  @override
  State<ClientTeamScreen> createState() => _ClientTeamScreenState();
}

class _ClientTeamScreenState extends State<ClientTeamScreen> {
  List<ClientProject> _projects = [];
  bool _isLoading = true;
  String _enterpriseName = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';
    if (token.isNotEmpty) {
      final projects = await ClientTeamService.getProjects(token);
      setState(() {
        _projects = projects;
        if (_projects.isNotEmpty) {
          _enterpriseName = _projects.first.enterpriseName;
        }
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(
            child: CircularProgressIndicator(color: Color(0xFFDA6C21)),
          )
        : _projects.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.people_outline,
                  size: 64,
                  color: Colors.white54,
                ),
                const SizedBox(height: 16),
                const Text(
                  'No projects found',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _loadData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDA6C21),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Enterprise Node (Root)
                    _buildNode(
                      title: 'ENTERPRISE',
                      name: _enterpriseName.isEmpty
                          ? 'MY COMPANY'
                          : _enterpriseName,
                      icon: Icons.business,
                      isRoot: true,
                    ),

                    // Connector Line
                    Container(
                      width: 2,
                      height: 30,
                      color: const Color(0xFFDA6C21),
                    ),

                    // Horizontal Branch Line
                    if (_projects.length > 1)
                      Container(
                        height: 2,
                        width:
                            (_projects.length - 1) * 180.0, // Approximate width
                        color: const Color(0xFFDA6C21),
                      ),

                    // Connector Lines to Projects
                    // This implies a tree structure.
                    // To make it look right with multiple children, we need vertical lines coming down from the branch line.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _projects.map((project) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Column(
                            children: [
                              // Vertical line connecting to branch line
                              Container(
                                width: 2,
                                height: 30,
                                color: const Color(0xFFDA6C21),
                              ),
                              // Project Node
                              _buildNode(
                                title: 'PROJECT',
                                name: project.name,
                                icon: Icons.folder_open,
                              ),

                              // New Logic: Supervisors
                              if (project.supervisors.isNotEmpty) ...[
                                // Line coming down from Project
                                Container(
                                  width: 2,
                                  height: 20,
                                  color: const Color(0xFFDA6C21),
                                ),
                                // Just showing the first one or stacking them?
                                // Based on image 'Oliver Clark' and 'Daniel Green' are single nodes below project.
                                // If multiple, stack them? For now, render them in a column with connecting lines.
                                Column(
                                  children: project.supervisors.map((sup) {
                                    return Column(
                                      children: [
                                        _buildNode(
                                          title: 'PROJECT SUPERVISOR',
                                          name: sup.supervisorName,
                                          icon: Icons.person,
                                          isSupervisor: true,
                                        ),
                                        // If more than one, add spacing/line?
                                        // For now, simple stack.
                                        const SizedBox(height: 10),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          );
  }

  Widget _buildNode({
    required String title,
    required String name,
    required IconData icon,
    bool isRoot = false,
    bool isSupervisor = false,
  }) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSupervisor
              ? const Color(0xFFFDC55E)
              : const Color(0xFFDA6C21),
          width: isRoot ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSupervisor
                  ? const Color(0xFFFDC55E)
                  : const Color(
                      0xFFDA6C21,
                    ), // Yellow for sup, Orange for others
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
