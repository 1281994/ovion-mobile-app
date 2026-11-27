import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:marquee/marquee.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_vacancy_service.dart';
import '../../../../models/client_vacancy_model.dart';
import '../../../../widgets/cards/folder_card.dart'; // Make sure this path is correct or adjust
import 'client_vacancies_details_screen.dart';
import 'client_vacancies_add_screen.dart';

class ClientVacanciesScreen extends StatefulWidget {
  const ClientVacanciesScreen({super.key});

  @override
  State<ClientVacanciesScreen> createState() => _ClientVacanciesScreenState();
}

class _ClientVacanciesScreenState extends State<ClientVacanciesScreen> {
  // State
  List<ClientVacancy> _vacancies = [];
  bool _isLoading = false;
  int _pageNumber = 1;
  int _totalPages = 1;
  final int _pageSize = 10;

  // Filters
  String _selectedStatus = 'All Statuses';
  String _selectedProjectFilter =
      'All Vacancies'; // "All Vacancies", "With Project", "Without Project"
  final TextEditingController _searchController = TextEditingController();

  // Scroll Controller for Pagination
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  // Filter Options
  List<String> get _statusOptions => [
    'All Statuses',
    'Active',
    'Inactive',
    'Deleted',
    'Pending',
    'Rejected',
    'Approved',
  ];
  List<String> get _projectFilterOptions => [
    'All Vacancies',
    'With Project',
    'Without Project',
  ];

  @override
  void initState() {
    super.initState();
    _fetchVacancies(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _pageNumber < _totalPages) {
      _fetchVacancies(page: _pageNumber + 1);
    }
  }

  Future<void> _fetchVacancies({int page = 1, bool reset = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      if (reset) {
        _vacancies = [];
        _pageNumber = 1;
      }
    });

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    // Map filters to API params if necessary (currently just passing simple params,
    // real implementation might need value mapping like 'Active' -> 1)
    // For now passing raw values or handling logic.
    // Since API definition for GetVacancies wasn't fully detailed on FILTER params mapping,
    // I'll assume client-side filtering or basic param passing.
    // However, for pagination to work with filters, the API MUST support them.
    // I will pass them as is or map if standard.

    String? statusParam;
    if (_selectedStatus != 'All Statuses') {
      switch (_selectedStatus) {
        case 'Active':
          statusParam = '1';
          break;
        case 'Inactive':
          statusParam = '2';
          break;
        case 'Deleted':
          statusParam = '3';
          break;
        // For Post statuses (4,5,6), we do NOT send statusParam to backend
        // because backend usually filters on Vacancy.Status (1,2,3).
        // We rely on client-side filtering for post statuses below.
        case 'Pending':
        case 'Rejected':
        case 'Approved':
          statusParam = null;
          break;
      }
    }

    bool? hasProject;
    if (_selectedProjectFilter == 'With Project') {
      hasProject = true;
    } else if (_selectedProjectFilter == 'Without Project') {
      hasProject = false;
    }

    // If filtering by Post Status, Search, OR Project, we need to fetch all data to filter client-side.
    // We first determine the total number of records dynamically from the API.
    bool needsClientSideFiltering =
        ['Pending', 'Rejected', 'Approved'].contains(_selectedStatus) ||
        _searchController.text.trim().isNotEmpty ||
        _selectedProjectFilter != 'All Vacancies';
    int effectivePageSize = _pageSize;
    int effectivePageNumber = page;

    if (needsClientSideFiltering) {
      try {
        // Step 1: Probe API with pageSize 1 to get the 'totalRecords' count
        final probe = await ClientVacancyService.getVacanciesPaginated(
          token: token,
          pageNumber: 1,
          pageSize: 1,
          status: statusParam,
          hasProject: hasProject,
          searchTerm: null,
        );
        if (probe.containsKey('totalRecords')) {
          int total = probe['totalRecords'];
          // Step 2: Set page size to total records to fetch everything in one go
          effectivePageSize = total > 0 ? total : 100;
          effectivePageNumber = 1;
        } else {
          effectivePageSize =
              1000; // Fallback if API response structure changes
        }
      } catch (e) {
        // print('Error probing total records: $e');
        effectivePageSize = 1000; // Fallback on error
      }
    }

    final response = await ClientVacancyService.getVacanciesPaginated(
      token: token,
      pageNumber: effectivePageNumber,
      pageSize: effectivePageSize, // Fetch more data if filtering
      status: statusParam,
      hasProject: hasProject,
      searchTerm: _searchController.text.isNotEmpty
          ? _searchController.text
          : null,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.containsKey('data')) {
          final List<dynamic> data = response['data'];
          final newVacancies = data
              .map((json) => ClientVacancy.fromJson(json))
              .toList();

          // Apply Client-Side Filtering if API doesn't support strict filtering yet
          // This is a temporary measure if backend doesn't filter.
          // But ideal is backend.
          List<ClientVacancy> filtered = newVacancies;

          // Status Filtering (Split between Vacancy status and Post status)
          if (_selectedStatus != 'All Statuses') {
            switch (_selectedStatus) {
              case 'Active':
                filtered = filtered.where((v) => v.status == 1).toList();
                break;
              case 'Inactive':
                filtered = filtered.where((v) => v.status == 2).toList();
                break;
              case 'Deleted':
                filtered = filtered.where((v) => v.status == 3).toList();
                break;
              case 'Pending':
                filtered = filtered
                    .where((v) => v.post != null && v.post!.status == 4)
                    .toList();
                break;
              case 'Rejected':
                filtered = filtered
                    .where((v) => v.post != null && v.post!.status == 5)
                    .toList();
                break;
              case 'Approved':
                filtered = filtered
                    .where((v) => v.post != null && v.post!.status == 6)
                    .toList();
                break;
            }
          }

          if (_selectedProjectFilter == 'With Project') {
            // Check if project exists AND has a valid ID (not empty/null treated as empty string by model)
            filtered = filtered
                .where(
                  (v) => v.project != null && v.project!.projectId.isNotEmpty,
                )
                .toList();
          } else if (_selectedProjectFilter == 'Without Project') {
            // Check if project is null OR has invalid ID (empty string)
            filtered = filtered
                .where((v) => v.project == null || v.project!.projectId.isEmpty)
                .toList();
          }

          // Search Term Filtering (Client-side fallback)
          if (_searchController.text.trim().isNotEmpty) {
            final term = _searchController.text.trim().toLowerCase();
            filtered = filtered
                .where((v) => v.vacancyTitle.toLowerCase().contains(term))
                .toList();
          }

          // Note: This logic filters ONLY the current page fetched.
          // If total filtering is needed, Backend must do it.

          if (reset) {
            _vacancies = filtered;
          } else {
            _vacancies.addAll(filtered);
          }

          _pageNumber = response['pageNumber'] ?? page;
          _totalPages = response['totalPages'] ?? 1;
        }
      });
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _onFilterChanged();
    });
  }

  void _onFilterChanged() {
    _fetchVacancies(reset: true);
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (_) {
      return dateStr;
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
      case 4:
        return Colors.orange; // Pending
      case 5:
        return Colors.redAccent; // Rejected
      case 6:
        return Colors.blue; // Approved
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
      case 4:
        return 'Pending';
      case 5:
        return 'Rejected';
      case 6:
        return 'Approved';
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
                  onSubmitted: (_) => _onFilterChanged(),
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 12),

                // Filters Row
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(_selectedStatus, _statusOptions, (
                        val,
                      ) {
                        setState(() => _selectedStatus = val!);
                        _onFilterChanged();
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDropdown(
                        _selectedProjectFilter,
                        _projectFilterOptions,
                        (val) {
                          setState(() => _selectedProjectFilter = val!);
                          _onFilterChanged();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Add Vacancy Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text(
                      'Add Vacancy',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF47721),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ClientVacanciesAddScreen(),
                        ),
                      );
                      if (result == true) {
                        _fetchVacancies(reset: true);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          // List Area
          Expanded(
            child: _vacancies.isEmpty && !_isLoading
                ? const Center(
                    child: Text(
                      'No vacancies found',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _vacancies.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _vacancies.length) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.orange,
                          ),
                        );
                      }

                      final vacancy = _vacancies[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onDoubleTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClientVacanciesDetailsScreen(
                                  vacancy: vacancy,
                                ),
                              ),
                            );
                            if (result == true) {
                              _fetchVacancies(reset: true);
                            }
                          },
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClientVacanciesDetailsScreen(
                                  vacancy: vacancy,
                                ),
                              ),
                            );
                            if (result == true) {
                              _fetchVacancies(reset: true);
                            }
                          },
                          child: FolderCard(
                            height: 190, // altura de la tarjeta
                            contentTopOffset: 40, // altura del contenido
                            width: double.infinity,
                            content: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // LEFT COLUMN: Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Title
                                        Row(
                                          children: [
                                            const Padding(
                                              padding: EdgeInsets.only(
                                                top: 4.0,
                                              ),
                                              child: Icon(
                                                Icons.work,
                                                size: 16,
                                                color: Colors.white,
                                              ),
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

                                        // Reduced gap
                                        const SizedBox(height: 2),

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
                                              child: SizedBox(
                                                height: 20,
                                                child: _buildMarqueeOrText(
                                                  '${vacancy.location}, ${vacancy.state}',
                                                  const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 4),

                                        // Dates
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.calendar_today,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${_formatDate(vacancy.startDate)} - ${_formatDate(vacancy.endDate)}',
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 13,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 4),

                                        // Project
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.business,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: SizedBox(
                                                height: 20,
                                                child: _buildMarqueeOrText(
                                                  vacancy.project?.name ??
                                                      'No Project Assigned',
                                                  const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 4),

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
                                                            (s) => s
                                                                .supervisorName,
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

                                  const SizedBox(width: 8),

                                  // RIGHT COLUMN: Status Pills
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(
                                              vacancy.status,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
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
                                        if (vacancy.post != null) ...[
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(
                                                vacancy.post!.status,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              _getStatusText(
                                                vacancy.post!.status,
                                              ),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ClientVacanciesDetailsScreen(
                                    vacancy: vacancy,
                                  ),
                                ),
                              );
                              if (result == true) {
                                _fetchVacancies(reset: true);
                              }
                            },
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
