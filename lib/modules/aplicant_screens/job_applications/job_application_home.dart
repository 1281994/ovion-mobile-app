import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../widgets/cards/job_applications_card.dart';
import '../../../../widgets/custom_search_bar.dart'; // <— añade este import

class JobApplicationHome extends StatefulWidget {
  final String userId;
  const JobApplicationHome({super.key, required this.userId});

  @override
  State<JobApplicationHome> createState() => _JobApplicationHomeState();
}

class _JobApplicationHomeState extends State<JobApplicationHome> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode(); // <— añade focus node
  final List<String> _statusOptions = [
    'All actions',
    'Postulated',
    'Rejected',
    'CV Reviewed',
    'Interview Scheduled',
    'Preselected',
    'Hired',
  ];
  String _selectedStatus = 'All actions';

  int _currentPage = 1;
  int _pageSize = 10; // nuevo: tamaño de página controlado desde aquí

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // _searchController.removeListener(_filterApplications);
    _searchController.dispose();
    _searchFocusNode.dispose(); // <— libera el focus node
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const borderColor = Color.fromARGB(255, 218, 108, 33);

    return Scaffold(
      // sin AppBar ni título
      backgroundColor: const Color.fromARGB(
        255,
        0,
        0,
        0,
      ), // fondo aplicado (0xFF2B262D)
      body: SafeArea(
        top: false, // evita espacio extra automático en la zona superior
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: Column(
            children: [
              // filtros arriba: dropdown encima, luego input, luego lista
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  8,
                ), // top = 8 para una pequeña separación
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Actions: título arriba + dropdown abajo (mismo diseño que State/City)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Actions',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedStatus,
                          isExpanded: true,
                          menuMaxHeight: 320,
                          dropdownColor: const Color(0xFF2C252F),
                          icon: const Icon(
                            Icons.expand_more,
                            color: Colors.white,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF2C252F),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: borderColor,
                                width: 2,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: borderColor,
                                width: 2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: borderColor,
                                width: 2.5,
                              ),
                            ),
                          ),
                          items: _statusOptions
                              .map(
                                (s) => DropdownMenuItem<String>(
                                  value: s,
                                  child: Text(
                                    s,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _selectedStatus = v);
                            // _filterApplications();
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Input de búsqueda debajo del dropdown
                    // Mismo diseño visual que el buscador de Vacancies
                    CustomSearchBar(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      hintText: 'Search...',
                      onChanged: (_) =>
                          setState(() {}), // Trigger UI update on change
                      onSearch: () {}, // Enter/Buscar aplica filtro
                    ),
                  ],
                ),
              ),

              // CONTROLES DE PAGINACIÓN: pageSize + prev / page / next
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 4.0,
                ),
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6.0,
                            vertical: 6.0,
                          ), // misma altura que _currentPage
                          decoration: BoxDecoration(
                            color: const Color(0xFF2C252F),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: DropdownButton<int>(
                            value: _pageSize,
                            isDense: true, // compacto
                            dropdownColor: const Color(0xFF2C252F),
                            underline: const SizedBox.shrink(),
                            iconEnabledColor: Colors.white,
                            iconSize: 20, // ícono más compacto
                            style: const TextStyle(
                              // texto más compacto
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() {
                                _pageSize = v;
                                _currentPage =
                                    1; // resetear a primera página al cambiar tamaño
                              });
                            },
                            items: List.generate(10, (i) => (i + 1) * 10).map((
                              v,
                            ) {
                              return DropdownMenuItem<int>(
                                value: v,
                                child: Text(
                                  '$v',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),

                    // Prev / current page / Next
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.chevron_left,
                            color: Colors.white,
                          ),
                          onPressed: _currentPage > 1
                              ? () => setState(
                                  () => _currentPage = _currentPage - 1,
                                )
                              : null,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2C252F),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$_currentPage',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.chevron_right,
                            color: Colors.white,
                          ),
                          onPressed: () =>
                              setState(() => _currentPage = _currentPage + 1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // LISTVIEW debajo de los filtros
              Expanded(
                child: Builder(
                  builder: (context) {
                    final usuarioProvider = Provider.of<UsuarioProvider>(
                      context,
                      listen: false,
                    );
                    final token = usuarioProvider.usuario?.token ?? '';
                    final userId = usuarioProvider.usuario?.id ?? widget.userId;
                    return JobApplicationsCard(
                      userId: userId,
                      authToken: token,
                      selectedStatus: _selectedStatus,
                      searchQuery: _searchController.text,
                      pageNumber:
                          _currentPage, // entero que controlas desde la UI
                      pageSize: _pageSize,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
