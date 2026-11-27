import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../../../../providers/usuario_provider.dart';
import '../../../../models/client_supervisor_model.dart';
import '../../../../services/client_supervisor_service.dart';

import '../../../../widgets/cards/folder_card.dart';

import 'client_supervisor_add_screen.dart';
import 'client_supervisor_details_screen.dart';

class ClientSupervisorsScreen extends StatefulWidget {
  const ClientSupervisorsScreen({super.key});

  @override
  State<ClientSupervisorsScreen> createState() =>
      _ClientSupervisorsScreenState();
}

class _ClientSupervisorsScreenState extends State<ClientSupervisorsScreen> {
  // Data State
  List<ClientSupervisor> _allSupervisors = [];
  List<ClientSupervisor> _filteredSupervisors = [];
  bool _isLoading = false;
  Timer? _debounce;

  // Filters State
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _selectedStatus = 'All Statuses';
  final List<String> _statusOptions = [
    'All Statuses',
    'Active',
    'Inactive',
    'Deleted',
    'Archived',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';

    if (token.isNotEmpty) {
      // Fetch ALL supervisors
      final response = await ClientSupervisorService.getSupervisors(
        token: token,
        pageNumber: 1,
        pageSize: 1000,
      );

      if (response != null) {
        if (mounted) {
          setState(() {
            _allSupervisors = response.data;
            _applyFilters();
          });
        }
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredSupervisors = _allSupervisors.where((s) {
        final matchesSearch =
            s.userName.toLowerCase().contains(query) ||
            s.email.toLowerCase().contains(query) ||
            s.addressOne.toLowerCase().contains(query) ||
            s.assignedProjects.any((p) => p.name.toLowerCase().contains(query));

        bool matchesStatus = true;
        if (_selectedStatus != 'All Statuses') {
          int targetStatus = 0;
          switch (_selectedStatus) {
            case 'Active':
              targetStatus = 1;
              break;
            case 'Inactive':
              targetStatus = 2;
              break;
            case 'Deleted':
              targetStatus = 3;
              break;
            case 'Archived':
              targetStatus = 4;
              break;
          }
          matchesStatus = (s.status == targetStatus);
        }

        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _applyFilters();
    });
  }

  Future<void> _exportExcel() async {
    if (_filteredSupervisors.isEmpty) {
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

      List<String> headers = [
        'Name',
        'Email',
        'Phone',
        'Address',
        'Status',
        'Email Confirmed',
      ];
      sheetObject.appendRow(headers.map((e) => TextCellValue(e)).toList());

      for (var s in _filteredSupervisors) {
        sheetObject.appendRow([
          TextCellValue(s.userName),
          TextCellValue(s.email),
          TextCellValue(s.phoneNumber),
          TextCellValue('${s.addressOne}, ${s.city}'),
          TextCellValue(_getStatusText(s.status)),
          TextCellValue(s.emailConfirmed ? 'Yes' : 'No'),
        ]);
      }

      var fileBytes = excel.save();
      if (fileBytes != null) {
        final directory = await getApplicationDocumentsDirectory();
        final String path =
            '${directory.path}/Supervisors_Export_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';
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
      // ignore: avoid_print
      print('Error exporting Excel: $e');
    }
  }

  // Helpers
  String _getStatusText(int status) {
    switch (status) {
      case 1:
        return 'Active';
      case 2:
        return 'Inactive';
      case 3:
        return 'Deleted';
      case 4:
        return 'Archived';
      default:
        return 'Unknown';
    }
  }

  void _openAddPage() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ClientSupervisorAddScreen(),
    );
    _loadData();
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
                    hintText: 'Search Supervisors...',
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
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 12),

                // Row 2: Export Button + Status Dropdown
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48, // Fixed height to match dropdown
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
                            ), //green
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: SizedBox(
                        height: 48, // Fixed height for alignment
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
                  ],
                ),
                const SizedBox(height: 12),

                // Add Supervisor Button (Full Width)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _openAddPage,
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text(
                      'Add Supervisor',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF47721),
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

          // Grid of Folder Cards
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFDA6C21)),
                  )
                : _filteredSupervisors.isEmpty
                ? const Center(
                    child: Text(
                      'No supervisors found',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                    itemCount: _filteredSupervisors.length,
                    itemBuilder: (context, index) {
                      final s = _filteredSupervisors[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: FolderCard(
                          width: double.infinity,
                          height: 170, // Reduced height
                          contentTopOffset: 40,
                          folderColor: const Color(0xFFF07B1E),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClientSupervisorDetailsScreen(
                                  supervisor: s,
                                ),
                              ),
                            );
                            _loadData();
                          },
                          content: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // LEFT COLUMN: Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Name
                                      Row(
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.only(top: 4.0),
                                            child: Icon(
                                              Icons.person,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              s.userName,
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

                                      // Email
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.email,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              s.email,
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

                                      // Phone (New Field)
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.phone,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              s.phoneNumber.isNotEmpty
                                                  ? s.phoneNumber
                                                  : 'No Phone',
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

                                      // Projects
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.work_outline,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              s.assignedProjects.isEmpty
                                                  ? 'No Projects'
                                                  : '${s.assignedProjects.length} Projects',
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

                                const SizedBox(width: 8),

                                // RIGHT COLUMN: Status & Dates
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Status Pill
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(s.status),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _getStatusText(s.status),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Created At Label
                                    const Text(
                                      'Created At',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 2),

                                    // Created At Date
                                    Text(
                                      _formatDate(s.createdAt),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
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

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MM/dd/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 1: // Active
        return Colors.green;
      case 0: // Inactive (assuming 0 is inactive based on previous code)
      case 2: // Inactive
        return Colors.grey;
      case 3: // Deleted
        return Colors.red;
      case 4: // Archived
        return Colors.brown;
      default:
        return Colors.grey;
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
}
