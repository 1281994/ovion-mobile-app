import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../widgets/modals/document_selection_modal_job.dart';

class JobApplicationsCard extends StatefulWidget {
  final String userId;
  final String? authToken;
  final String? selectedStatus;
  final String? searchQuery;
  // nuevos parámetros para paginación
  final int pageNumber;
  final int pageSize;

  const JobApplicationsCard({
    super.key,
    required this.userId,
    this.authToken,
    this.selectedStatus,
    this.searchQuery,
    this.pageNumber = 1,
    this.pageSize = 10,
  });

  @override
  State<JobApplicationsCard> createState() => _JobApplicationsCardState();
}

class _JobApplicationsCardState extends State<JobApplicationsCard> {
  // endpoint base (querystring se genera dinámicamente con pageNumber/pageSize)
  static const _endpoint =
      'https://ovion-rest.azurewebsites.net/api/Recruiter/Applications/Get';
  late Future<List<dynamic>> _applications;

  // Map to associate statuses with icons
  final Map<String, IconData> _statusIcons = {
    'Applied': Icons.person_add,
    'CV Reviewed': Icons.description,
    'Interview Process': Icons.schedule,
    'Pre-selected': Icons.check_circle_outline,
    'Finalist': Icons.star_border,
    'Rejected': Icons.cancel,
    'Hired': Icons.work,
  };

  @override
  void initState() {
    super.initState();
    _applications = fetchApplications();
  }

  @override
  void didUpdateWidget(covariant JobApplicationsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // si cambia paginación o token, recargar
    if (oldWidget.pageNumber != widget.pageNumber ||
        oldWidget.pageSize != widget.pageSize ||
        oldWidget.authToken != widget.authToken) {
      setState(() {
        _applications = fetchApplications();
      });
    }
  }

  Future<List<dynamic>> fetchApplications() async {
    final uri = Uri.parse(_endpoint).replace(
      queryParameters: {
        'vacancyId': '',
        'pageNumber': widget.pageNumber.toString(),
        'pageSize': widget.pageSize.toString(),
      },
    );
    final headers = <String, String>{'Content-Type': 'application/json'};
    if ((widget.authToken ?? '').isNotEmpty) {
      headers['Authorization'] = 'Bearer ${widget.authToken}';
    }

    try {
      final response = await http.get(uri, headers: headers);
      if (response.statusCode != 200) return [];
      final body = jsonDecode(response.body);
      if (body is Map &&
          body['applications'] is Map &&
          body['applications']['data'] is List) {
        return List<dynamic>.from(body['applications']['data']);
      }
      return [];
    } catch (e) {
      debugPrint('fetchApplications error: $e');
      return [];
    }
  }

  String _getVacancyTitle(Map<String, dynamic> item) {
    final vacancy = item['vacancy'];
    if (vacancy is Map &&
        (vacancy['vacancyTitle'] as String?)?.isNotEmpty == true) {
      return vacancy['vacancyTitle'].toString();
    }
    final title2 = item['vacancyTitle'] as String?;
    if (title2?.isNotEmpty == true) return title2!;
    final role = item['role'] as String?;
    if (role?.isNotEmpty == true) return role!;
    final enterprise = (vacancy is Map
        ? vacancy['enterprise']
        : item['enterprise']);
    if (enterprise is Map &&
        (enterprise['name'] as String?)?.isNotEmpty == true) {
      return enterprise['name'].toString();
    }
    return 'Untitled';
  }

  String _formatDate(dynamic v) {
    if (v == null) return '';
    try {
      final d = DateTime.parse(v.toString());
      final dd = d.day.toString().padLeft(2, '0');
      final mm = d.month.toString().padLeft(2, '0');
      final yyyy = d.year;
      final hh = d.hour.toString().padLeft(2, '0');
      final min = d.minute.toString().padLeft(2, '0');
      return '$dd/$mm/$yyyy $hh:$min';
    } catch (_) {
      return v.toString();
    }
  }

  String _mapApplicationStatus(dynamic state) {
    final s = int.tryParse((state ?? '').toString());
    if (s == null) return '';
    switch (s) {
      case 6:
        return 'Hired';
      case 4:
        return 'Interview Scheduled';
      case 2:
        return 'Rejected';
      case 1:
        return 'Applied';
      case 3:
        return 'CV Reviewed';
      default:
        return 'Status $s';
    }
  }

  Color _statusColor(dynamic state) {
    final s = int.tryParse((state ?? '').toString());
    switch (s) {
      case 1:
        return Colors.green;
      case 6:
        return Colors.pink;
      case 4:
        return Colors.orange;
      case 2:
        return Colors.red;
      case 3:
        return Colors.yellow.shade700;
      default:
        return Colors.white60;
    }
  }

  List<Widget> _buildDetails(Map<String, dynamic> app) {
    final rows = <Widget>[];

    void addBlock(String label, dynamic value, {bool isDate = false}) {
      if (value == null) return;
      final text = isDate ? _formatDate(value) : value.toString();
      final icon =
          _statusIcons[label] ??
          Icons.help_outline; // Default icon if label not found
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: const Color.fromARGB(
                  255,
                  255,
                  152,
                  0,
                ), // Orange color from your design
                child: Icon(icon, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final hireObj = app['hire'];
    if (hireObj is Map) {
      final hiringDate = hireObj['hiringDate'] ?? hireObj['startDate'];
      addBlock('Hired', hiringDate, isDate: true);
    } else if (app['contractStart'] != null) {
      addBlock('Hired', app['contractStart'], isDate: true);
    }

    addBlock('Applied', app['postulatedAt'], isDate: true);
    addBlock('CV Reviewed', app['cvViewedAt'], isDate: true);
    addBlock('Interview Process', app['processStartedAt'], isDate: true);
    addBlock('Pre-selected', app['preselectedAt'], isDate: true);
    addBlock('Finalist', app['finalistAt'], isDate: true);
    addBlock('Rejected', app['rejectedAt'], isDate: true);

    return rows;
  }

  @override
  Widget build(BuildContext context) {
    const cardBg = Color.fromARGB(255, 53, 46, 53);

    return FutureBuilder<List<dynamic>>(
      future: _applications,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }

        final allItems = snapshot.data ?? [];
        final selected = (widget.selectedStatus ?? 'All actions');
        final query = (widget.searchQuery ?? '').trim().toLowerCase();

        bool matchesSelected(Map<String, dynamic> app) {
          if (selected == 'All actions') return true;
          final s = int.tryParse((app['status'] ?? '').toString());
          switch (selected) {
            case 'Postulated':
              return s == 1;
            case 'CV Reviewed':
              return s == 3;
            case 'Interview Scheduled':
              return s == 4;
            case 'Hired':
              return s == 6;
            case 'Rejected':
              return s == 2;
            case 'Preselected':
              return app['preselectedAt'] != null;
            default:
              return true;
          }
        }

        final items = allItems.where((raw) {
          if (raw is! Map) return false;
          final app = Map<String, dynamic>.from(raw);
          final title = _getVacancyTitle(app).toLowerCase();
          final enterpriseName =
              ((app['vacancy'] is Map)
                  ? (app['vacancy']['enterprise']?['name'] as String?)
                  : (app['enterprise']?['name'] as String?)) ??
              '';
          final matchesQuery =
              query.isEmpty ||
              title.contains(query) ||
              enterpriseName.toLowerCase().contains(query);
          return matchesQuery && matchesSelected(app);
        }).toList();

        if (items.isEmpty) {
          return const Center(
            child: Text(
              'No applications found',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        return ListView.builder(
          itemCount: items.length,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemBuilder: (context, index) {
            final raw = items[index];
            final app = (raw is Map)
                ? Map<String, dynamic>.from(raw)
                : <String, dynamic>{};
            final vacancy = app['vacancy'] as Map<String, dynamic>?;
            final enterprise = vacancy != null
                ? (vacancy['enterprise'] as Map<String, dynamic>?)
                : (app['enterprise'] as Map<String, dynamic>?);
            final vacancyTitle = _getVacancyTitle(app);
            final enterpriseName =
                (enterprise != null
                    ? (enterprise['name'] as String?)
                    : (app['enterprise']?['name'] as String?)) ??
                'Unknown company';

            final mappedStatus = _mapApplicationStatus(app['status']);
            final statusColor = _statusColor(app['status']);

            return Card(
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vacancyTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            enterpriseName,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._buildDetails(app),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            final resourceId =
                                (app['applicationId'] ??
                                        (app['vacancy'] is Map
                                            ? app['vacancy']['vacancyId']
                                            : null) ??
                                        '')
                                    .toString();
                            debugPrint(
                              'Attach Documents pressed. resourceId=$resourceId app=${jsonEncode(app)}',
                            );
                            if (resourceId.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('No document resource id'),
                                ),
                              );
                              return;
                            }
                            showDialog(
                              context: context,
                              builder: (context) => DocumentSelectionModal(
                                userId: widget.userId,
                                resourceId: resourceId,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text(
                            'Attach Documnents',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (mappedStatus.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 6.0,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor,
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: Text(
                              mappedStatus,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
