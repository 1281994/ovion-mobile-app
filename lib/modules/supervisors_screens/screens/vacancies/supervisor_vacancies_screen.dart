import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marquee/marquee.dart';
import 'package:excel/excel.dart' hide TextSpan;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../models/supervisor_vacancy_model.dart';
import '../../../../services/supervisor_vacancy_service.dart';
import '../../../../widgets/cards/folder_card.dart';
import 'supervisor_vacancies_details_screen.dart';

class SupervisorVacanciesScreen extends StatefulWidget {
  const SupervisorVacanciesScreen({super.key});

  @override
  State<SupervisorVacanciesScreen> createState() =>
      _SupervisorVacanciesScreenState();
}

class _SupervisorVacanciesScreenState extends State<SupervisorVacanciesScreen> {
  List<SupervisorVacancy> _allVacancies = [];
  List<SupervisorVacancy> _filteredVacancies = [];
  bool _isLoading = false;

  // Filters
  String _selectedStatus = 'All Statuses';
  final TextEditingController _searchController = TextEditingController();
  final int _pageSize = 1000; // Fetch all logic as requested

  List<String> get _statusOptions => [
    'All Statuses',
    'Active',
    'Inactive',
    'Deleted',
  ];

  @override
  void initState() {
    super.initState();
    _fetchVacancies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchVacancies() async {
    setState(() => _isLoading = true);

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    final response = await SupervisorVacancyService.getVacancies(
      token: token,
      pageNumber: 1,
      pageSize: _pageSize,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.containsKey('data')) {
          final List<dynamic> data = response['data'];
          _allVacancies = data
              .map((json) => SupervisorVacancy.fromJson(json))
              .toList();
          _filterVacancies();
        }
      });
    }
  }

  void _filterVacancies() {
    setState(() {
      _filteredVacancies = _allVacancies.where((v) {
        // Status Filter
        if (_selectedStatus != 'All Statuses') {
          final statusMap = {'Active': 1, 'Inactive': 2, 'Deleted': 3};
          if (v.status != statusMap[_selectedStatus]) return false;
        }

        // Search Filter
        if (_searchController.text.isNotEmpty) {
          final term = _searchController.text.toLowerCase();
          final title = v.vacancyTitle.toLowerCase();
          final location = v.location.toLowerCase();
          final category = v.jobCategory.name.toLowerCase();

          if (!title.contains(term) &&
              !location.contains(term) &&
              !category.contains(term)) {
            return false;
          }
        }

        return true;
      }).toList();
    });
  }

  Future<void> _exportToExcel() async {
    if (_filteredVacancies.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No data to export')));
      return;
    }

    // Create Excel
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Vacancies'];
    excel.delete('Sheet1'); // Remove default sheet

    // Headers
    List<String> headers = [
      'Title',
      'Address',
      'Job Category',
      'Description',
      'Required Positions',
      'Work Availability',
      'Physical Requirements',
      'Supervisors',
      'Project',
      'Enterprise',
      'Status',
      'Created At',
    ];
    sheetObject.appendRow(headers.map((e) => TextCellValue(e)).toList());

    // Data
    for (var v in _filteredVacancies) {
      String address = [
        v.location,
        v.city,
        v.state,
        v.zipCode ?? '',
      ].where((s) => s.isNotEmpty).join(', ');
      String physicalReqs = v.physicalRequirements
          .map((e) => e.name)
          .join(', ');
      String supervisors = v.supervisors
          .map((s) => s.supervisorName)
          .join(', ');

      sheetObject.appendRow([
        TextCellValue(v.vacancyTitle),
        TextCellValue(address),
        TextCellValue(v.jobCategory.name),
        TextCellValue(v.description), // Description
        IntCellValue(v.requiredPositions),
        TextCellValue(v.workAvailability.name), // Work Availability
        TextCellValue(physicalReqs), // Physical Requirements
        TextCellValue(supervisors),
        TextCellValue(
          '',
        ), // Project (Not in model currently, leaving empty as placeholder based on image)
        TextCellValue(
          '',
        ), // Enterprise (Not in model currently, leaving empty as placeholder based on image)
        TextCellValue(_getStatusText(v.status)),
        TextCellValue(v.createdAt),
      ]);
    }

    // Save
    try {
      Directory? tempDir = await getTemporaryDirectory();
      String tempPath = tempDir.path;
      final String fileName =
          'vacancies_export_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final String filePath = '$tempPath/$fileName';

      final List<int>? fileBytes = excel.save();
      if (fileBytes != null) {
        File(filePath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(fileBytes);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Exported to $fileName'),
              action: SnackBarAction(
                label: 'Open',
                onPressed: () => OpenFile.open(filePath),
              ),
            ),
          );
        }
      }
    } catch (e) {
      // print('Error exporting excel: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error exporting: $e')));
      }
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 1:
        return Colors.green; // Active
      case 2:
        return const Color(0xFF8E9092); // Inactive
      case 3:
        return Colors.red; // Deleted
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(int status) {
    switch (status) {
      case 1:
        return 'Active';
      case 2:
        return 'Inactive';
      case 3:
        return 'Deleted';
      default:
        return 'Unknown';
    }
  }

  Widget _buildMarqueeOrText(String text, TextStyle style) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final span = TextSpan(text: text, style: style);
        final tp = TextPainter(
          text: span,
          maxLines: 1,
          textDirection: TextDirection.ltr,
        );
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
          return Text(
            text,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.visible,
          );
        }
      },
    );
  }

  Widget _buildDropdown(
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: 48,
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
          // Controls Area
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Row: Dropdown + Export Button
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(_selectedStatus, _statusOptions, (
                        val,
                      ) {
                        setState(() {
                          _selectedStatus = val!;
                          _filterVacancies();
                        });
                      }),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 48,
                      width: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(
                            0xFF0D7336,
                          ), // Excel green-ish
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _exportToExcel,
                        child: const Icon(Icons.download, color: Colors.white),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Search Bar
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (_) => _filterVacancies(),
                  decoration: InputDecoration(
                    hintText: 'Search vacancies...',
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
                ),
              ],
            ),
          ),

          // List Area
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.orange),
                  )
                : _filteredVacancies.isEmpty
                ? const Center(
                    child: Text(
                      'No vacancies found',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredVacancies.length,
                    itemBuilder: (context, index) {
                      final vacancy = _filteredVacancies[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FolderCard(
                          height: 160,
                          contentTopOffset: 30, // Ajuste para el contenido
                          width: double.infinity,
                          folderColor: const Color(0xFFF07B1E), // Color Ovion
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    SupervisorVacanciesDetailsScreen(
                                      vacancy: vacancy,
                                    ),
                              ),
                            );
                          },
                          content: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left Column: Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Title
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.work,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: SizedBox(
                                              height: 24,
                                              child: _buildMarqueeOrText(
                                                vacancy.vacancyTitle,
                                                const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),

                                      // Location
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              vacancy.location,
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
                                      const SizedBox(height: 6),

                                      // Category
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.category,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              vacancy.jobCategory.name,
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

                                      const SizedBox(height: 6),

                                      // Supervisors
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.people,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              vacancy.supervisors.isNotEmpty
                                                  ? vacancy.supervisors
                                                        .map(
                                                          (s) =>
                                                              s.supervisorName,
                                                        )
                                                        .join(', ')
                                                  : 'No Supervisors',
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

                                const SizedBox(width: 12),

                                // Right Column: Status
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(vacancy.status),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _getStatusText(vacancy.status),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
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
