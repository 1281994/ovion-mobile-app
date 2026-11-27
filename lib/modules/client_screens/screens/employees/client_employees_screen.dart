import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../../../../providers/usuario_provider.dart';
import '../../../../models/client_employee_model.dart';
import '../../../../services/client_employee_service.dart';
import '../../../../widgets/cards/folder_card.dart';

import 'client_employees_details_screen.dart';

class ClientEmployeesScreen extends StatefulWidget {
  const ClientEmployeesScreen({super.key});

  @override
  State<ClientEmployeesScreen> createState() => _ClientEmployeesScreenState();
}

class _ClientEmployeesScreenState extends State<ClientEmployeesScreen> {
  // Data State
  List<ClientEmployee> _allEmployees = []; // Master list
  List<ClientEmployee> _filteredEmployees = []; // Filtered list

  bool _isLoading = false;

  // Pagination State
  int _pageNumber = 1;
  final int _pageSize = 10; // Default to 10 matching dropdown
  int _totalRecords = 0;
  int _totalPages = 1;

  // Filters State
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _selectedStatus = 'All Statuses';
  final List<String> _statusOptions = ['All Statuses', 'Active', 'Inactive'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
    // Listen to search changes for real-time filtering
    _searchController.addListener(() {
      _applyFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';

    if (token.isNotEmpty) {
      // Fetch ALL employees (using large page size) to support client-side filtering
      final response = await ClientEmployeeService.getEmployees(
        token: token,
        pageNumber: 1,
        pageSize: 1000,
        searchQuery: '', // Fetch all, permit local search
      );

      if (response != null) {
        if (mounted) {
          setState(() {
            _allEmployees = response.data;
            _applyFilters(); // Initial filter application
          });
        }
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  // --- EXCEL EXPORT ---
  Future<void> _exportExcel() async {
    // Logic update: Export the currently filtered list (_filteredEmployees)
    // This supports both "Export All" (when no filter) and "Export Filtered" (when filtered)

    if (_filteredEmployees.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No data to export')));
      return;
    }

    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Preparing export...')));

      var excel = Excel.createExcel();
      Sheet sheetObject = excel['Sheet1'];

      // Headers
      List<String> headers = [
        'Name',
        'Last Postulated Position',
        'Last Hired Position',
        'Contract Start',
        'Contract End',
        'Enterprise',
        'Status',
      ];
      sheetObject.appendRow(headers.map((e) => TextCellValue(e)).toList());

      // Use _filteredEmployees directly
      for (var e in _filteredEmployees) {
        final hire = e.hireDetails;
        final statusText = _getStatusText(hire?.status ?? 0);

        sheetObject.appendRow([
          TextCellValue(e.applicantName),
          TextCellValue(e.lastPostulatedPosition),
          TextCellValue(hire?.vacancyTitle ?? 'N/A'),
          TextCellValue(_formatDate(hire?.startDate)),
          TextCellValue(_formatDate(hire?.endDate)),
          TextCellValue(hire?.enterpriseName ?? e.lastEnterprise),
          TextCellValue(statusText),
        ]);
      }

      var fileBytes = excel.save();
      if (fileBytes != null) {
        final directory = await getApplicationDocumentsDirectory();
        final String path =
            '${directory.path}/Employees_Export_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';
        final File file = File(path);
        await file.writeAsBytes(fileBytes);

        await OpenFile.open(path);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Export successful!')));
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error exporting Excel: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error exporting Excel: $e')));
      }
    }
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredEmployees = _allEmployees.where((e) {
        // 1. Name Filter
        final matchesName = e.applicantName.toLowerCase().contains(query);

        // 2. Status Filter
        bool matchesStatus = true;

        final status = e.hireDetails?.status ?? 0;
        // Logic: 1 = Active, 0/2 = Inactive
        if (_selectedStatus == 'Active') {
          matchesStatus = (status == 1);
        } else if (_selectedStatus == 'Inactive') {
          matchesStatus = (status == 0 || status == 2);
        }
        // 'All Statuses' implies true

        return matchesName && matchesStatus;
      }).toList();

      _totalRecords = _filteredEmployees.length;
      _totalPages = (_totalRecords / _pageSize).ceil();
      if (_totalPages == 0) _totalPages = 1;

      // Reset to page 1 if current page is out of bounds
      if (_pageNumber > _totalPages) _pageNumber = 1;
    });
  }

  // --- UI Builders ---

  String _getStatusText(int status) {
    switch (status) {
      case 1:
        return 'Active';
      case 2:
      case 0:
      default:
        return 'Inactive';
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 1: // Active
        return const Color.fromARGB(120, 0, 255, 0);
      case 0: // Inactive
      case 2: // Inactive
        return const Color.fromARGB(120, 128, 128, 128);
      case 3: // Deleted
        return const Color.fromARGB(120, 255, 0, 0);
      case 4: // Archived
        return const Color.fromARGB(120, 121, 85, 72);
      default:
        return const Color.fromARGB(120, 128, 128, 128);
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MM/dd/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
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
                    hintText: 'Search employees...',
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
                const SizedBox(height: 12),

                // Filters Row (Status + Export)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: _buildDropdown(_selectedStatus, _statusOptions, (
                          val,
                        ) {
                          if (val != null) {
                            setState(() => _selectedStatus = val);
                            _applyFilters();
                          }
                        }),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _exportExcel,
                          icon: const Icon(
                            Icons.file_download_outlined,
                            size: 22,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Export',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              120,
                              0,
                              255,
                              0,
                            ), // verde
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Grid of Folder Cards
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFDA6C21)),
                  )
                : _filteredEmployees.isEmpty
                ? const Center(
                    child: Text(
                      'No employees found',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                    itemCount: _filteredEmployees.length,
                    itemBuilder: (context, index) {
                      final e = _filteredEmployees[index];
                      final hire = e.hireDetails;
                      final status = hire?.status ?? 0; // 1 Active, 2 Inactive

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: FolderCard(
                          width: double.infinity,
                          height: 170, // Reduced height
                          contentTopOffset: 40,
                          folderColor: const Color(0xFFF07B1E),
                          onDoubleTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ClientEmployeesDetailsScreen(employee: e),
                              ),
                            );
                          },
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ClientEmployeesDetailsScreen(employee: e),
                              ),
                            );
                          },
                          content: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // LEFT COLUMN: Information
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Name
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.person,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              e.applicantName,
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
                                      const SizedBox(height: 6),

                                      // Pos: Last Postulated Position
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.work_outline,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Pos: ${e.lastPostulatedPosition}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),

                                      // Hired: Vacancy Title
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.work,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Hired: ${hire?.vacancyTitle ?? 'N/A'}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),

                                      // End: Date
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'End: ${_formatDate(hire?.endDate)}',
                                              style: const TextStyle(
                                                color: Colors.white,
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

                                // RIGHT COLUMN: Status
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(status),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _getStatusText(status),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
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
