import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../../widgets/cards/work_experience_card.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../widgets/custom_search_bar.dart'; // buscador con mismo diseño visual

class SupervisorEmploymentHistoryScreen extends StatefulWidget {
  final String userId;
  const SupervisorEmploymentHistoryScreen({super.key, required this.userId});

  @override
  State<SupervisorEmploymentHistoryScreen> createState() =>
      _SupervisorEmploymentHistoryScreenState();
}

class _SupervisorEmploymentHistoryScreenState
    extends State<SupervisorEmploymentHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode =
      FocusNode(); // focus para el CustomSearchBar
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();

  List<dynamic> _workExperiences = [];
  List<dynamic> _filteredExperiences = [];
  bool _loading = true;
  String? _error;
  // paginación
  int _currentPage = 1;
  int _pageSize = 10;
  int? _totalPages;

  @override
  void initState() {
    super.initState();
    _fetchWorkExperiences();
    _searchController.addListener(_filterExperiences);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterExperiences);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _fromDateController.dispose();
    _toDateController.dispose();
    super.dispose();
  }

  Future<void> _fetchWorkExperiences() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Primero hacemos una llamada para obtener el totalRecords
      final initialUrl =
          Uri.parse(
            'https://ovion-rest.azurewebsites.net/api/Supervisor/Employees/GetEmploymentHistory',
          ).replace(
            queryParameters: {
              'userId': widget.userId,
              'pageNumber': '1',
              'pageSize': '10',
            },
          );
      final usuarioProvider = Provider.of<UsuarioProvider>(
        context,
        listen: false,
      );
      final token = usuarioProvider.usuario?.token ?? '';

      final initialResponse = await http.get(
        initialUrl,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (!mounted) return;

      if (initialResponse.statusCode == 200) {
        final initialData = json.decode(initialResponse.body);
        int totalRecords = 10; // default

        if (initialData is Map && initialData['totalRecords'] != null) {
          totalRecords =
              int.tryParse(initialData['totalRecords'].toString()) ?? 10;
        }

        // Ahora hacemos la llamada con todos los registros
        final url =
            Uri.parse(
              'https://ovion-rest.azurewebsites.net/api/Supervisor/Employees/GetEmploymentHistory',
            ).replace(
              queryParameters: {
                'userId': widget.userId,
                'pageNumber': _currentPage.toString(),
                'pageSize': totalRecords
                    .toString(), // Traer todos los registros
              },
            );

        final response = await http.get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        if (!mounted) return;

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          List<dynamic> list = [];

          if (data is Map && data['data'] is List) {
            list = List<dynamic>.from(data['data']);
            if (data['totalPages'] != null) {
              _totalPages =
                  int.tryParse(data['totalPages'].toString()) ?? _totalPages;
            } else if (data['totalRecords'] != null) {
              final total = int.tryParse(data['totalRecords'].toString()) ?? 0;
              _totalPages = (_pageSize > 0) ? (total / _pageSize).ceil() : null;
            }
          } else if (data is List) {
            list = List<dynamic>.from(data);
            _totalPages = null;
          }

          setState(() {
            _workExperiences = list;
            _filteredExperiences = List.from(_workExperiences);
            _loading = false;
          });
        } else {
          if (!mounted) return;
          setState(() {
            _error = 'Error loading data: ${response.statusCode}';
            _loading = false;
          });
        }
      } else {
        if (!mounted) return;
        setState(() {
          _error = 'Error loading data: ${initialResponse.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Connection error';
        _loading = false;
      });
    }
  }

  void _filterExperiences() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() => _filteredExperiences = List.from(_workExperiences));
      return;
    }

    setState(() {
      _filteredExperiences = _workExperiences.where((item) {
        final workerName = (item['workerName'] ?? '').toString().toLowerCase();
        final role = (item['role'] ?? '').toString().toLowerCase();
        final location = (item['location'] ?? '').toString().toLowerCase();
        final jobCategory = (item['jobCategory'] ?? '')
            .toString()
            .toLowerCase();
        final workAvailability = (item['workAvailability'] ?? '')
            .toString()
            .toLowerCase();

        String supervisorNames = '';
        final sup = item['supervisors'];
        if (sup is List) {
          supervisorNames = sup
              .map((s) {
                if (s == null) return '';
                return (s['supervisorName'] ?? '').toString().toLowerCase();
              })
              .join(' ');
        }

        return workerName.contains(query) ||
            role.contains(query) ||
            location.contains(query) ||
            jobCategory.contains(query) ||
            workAvailability.contains(query) ||
            supervisorNames.contains(query);
      }).toList();
    });
  }

  void _applyDateRangeFilter() {
    if (_fromDateController.text.isEmpty || _toDateController.text.isEmpty) {
      setState(() => _filteredExperiences = List.from(_workExperiences));
      return;
    }

    DateTime? parseDDMMYYYY(String s) {
      try {
        final parts = s.split('/');
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      } catch (_) {
        return null;
      }
    }

    final from = parseDDMMYYYY(_fromDateController.text);
    final to = parseDDMMYYYY(_toDateController.text);
    if (from == null || to == null) return;

    setState(() {
      _filteredExperiences = _workExperiences.where((item) {
        final cs = (item['contractStart'] ?? '').toString();
        final ce = (item['contractEnd'] ?? '').toString();
        DateTime? start;
        DateTime? end;
        try {
          if (cs.isNotEmpty) start = DateTime.parse(cs);
        } catch (_) {}
        try {
          if (ce.isNotEmpty) end = DateTime.parse(ce);
        } catch (_) {}

        // si ambos nulos, excluir
        if (start == null && end == null) return false;
        final actualStart = start ?? end!;
        final actualEnd = end ?? start!;

        // overlapped range
        return !(actualEnd.isBefore(from) || actualStart.isAfter(to));
      }).toList();
    });
  }

  // Limpia los filtros de fecha y restaura la lista completa
  void _resetDateFilter() {
    _fromDateController.clear();
    _toDateController.clear();
    setState(() => _filteredExperiences = List.from(_workExperiences));
  }

  @override
  Widget build(BuildContext context) {
    // final borderColor = const Color.fromARGB(255, 218, 108, 33);
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Row superior: calendarios + botón Reset a la derecha
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: TextField(
                          controller: _fromDateController,
                          readOnly: true,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'dd/mm/aaaa',
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.light(
                                      primary: Color(0xFFF47721),
                                      onPrimary: Colors.white,
                                      surface: Colors.white,
                                      onSurface: Colors.black,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (pickedDate != null) {
                              _fromDateController.text =
                                  "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: TextField(
                          controller: _toDateController,
                          readOnly: true,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'dd/mm/aaaa',
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.light(
                                      primary: Color(0xFFF47721),
                                      onPrimary: Colors.white,
                                      surface: Colors.white,
                                      onSurface: Colors.black,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (pickedDate != null) {
                              _toDateController.text =
                                  "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 45,
                      child: ElevatedButton(
                        onPressed: _applyDateRangeFilter,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF47721),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: const Text(
                          'Filter',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 45,
                      child: ElevatedButton(
                        onPressed: _resetDateFilter,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF47721),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: const Text(
                          'Reset',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Input de Search debajo de los calendarios
                CustomSearchBar(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  hintText: 'Search...',
                  onChanged: (_) =>
                      _filterExperiences(), // sigue filtrando en vivo
                  onSearch: _filterExperiences, // Enter/Buscar aplica filtro
                ),

                const SizedBox(height: 12),

                // CONTROLES DE PAGINACIÓN: pageSize + prev / page / next
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // pageSize dropdown (10..100 paso 10)
                      Row(
                        children: [
                          const Text(
                            'Page size:',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C252F),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            alignment: Alignment.center,
                            child: DropdownButton<int>(
                              value: _pageSize,
                              isDense: true,
                              dropdownColor: const Color(0xFF2C252F),
                              underline: const SizedBox.shrink(),
                              icon: const Icon(
                                Icons.arrow_drop_down,
                                color: Colors.white,
                                size: 20,
                              ),
                              iconEnabledColor: Colors.white,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              onChanged: (v) {
                                if (v == null) return;
                                setState(() {
                                  _pageSize = v;
                                  _currentPage = 1;
                                });
                                _fetchWorkExperiences();
                              },
                              items: List.generate(10, (i) => (i + 1) * 10).map(
                                (v) {
                                  return DropdownMenuItem<int>(
                                    value: v,
                                    child: Text(
                                      '$v',
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                },
                              ).toList(),
                            ),
                          ),
                        ],
                      ),

                      // prev / current page / next
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.chevron_left,
                              color: Colors.white,
                            ),
                            onPressed: _currentPage > 1
                                ? () {
                                    setState(
                                      () => _currentPage = _currentPage - 1,
                                    );
                                    _fetchWorkExperiences();
                                  }
                                : null,
                          ),
                          Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C252F),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _totalPages != null
                                  ? '$_currentPage / $_totalPages'
                                  : '$_currentPage',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.chevron_right,
                              color: Colors.white,
                            ),
                            onPressed:
                                (_totalPages == null ||
                                    _currentPage < _totalPages!)
                                ? () {
                                    setState(
                                      () => _currentPage = _currentPage + 1,
                                    );
                                    _fetchWorkExperiences();
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFF47721)),
                  )
                : _error != null
                ? Center(
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    itemCount: _filteredExperiences.length,
                    itemBuilder: (context, index) {
                      final item = _filteredExperiences[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: WorkerCard(
                          hireId: item['hireId'] ?? '',
                          workerName: item['workerName'] ?? '',
                          role: item['role'] ?? '',
                          contractStart: item['contractStart'] ?? '',
                          contractEnd: item['contractEnd'] ?? '',
                          duration: item['duration'] ?? 0,
                          location: item['location'] ?? '',
                          jobCategory: item['jobCategory'] ?? '',
                          workAvailability: item['workAvailability'] ?? '',
                          enterprise: item['enterprise'] ?? {},
                          project:
                              item['project'] ?? {}, // Pasar el objeto project
                          supervisors: item['supervisors'] ?? [],
                          documents: item['documents'] ?? [],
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
