import 'package:flutter/material.dart';
import '../../../../widgets/custom_search_bar.dart';
import '../../../../widgets/cards/vacante_card.dart';
import '../../../../services/search_vacancies.dart';

class VacanciesScreen extends StatelessWidget {
  const VacanciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VacanciesContent();
  }
}

class VacanciesContent extends StatefulWidget {
  const VacanciesContent({super.key});

  @override
  State<VacanciesContent> createState() => _VacanciesContentState();
}

class _VacanciesContentState extends State<VacanciesContent> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<Vacancy> _vacancies = [];
  List<Vacancy> _filteredVacancies = [];
  bool _loading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchVacancies();
  }

  Future<void> _fetchVacancies([String? query]) async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final results = await SearchVacanciesService.searchVacancies(query: query);
      setState(() {
        _vacancies = results;
        _filteredVacancies = _filterVacancies(query ?? '', results);
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading vacancies';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  List<Vacancy> _filterVacancies(String query, List<Vacancy> source) {
    if (query.isEmpty) return List.from(source);
    final q = query.toLowerCase();
    return source.where((v) =>
        v.vacancyTitle.toLowerCase().contains(q) ||
        (v.enterpriseName ?? '').toLowerCase().contains(q) ||
        (v.location).toLowerCase().contains(q) ||
        (v.city).toLowerCase().contains(q) ||
        (v.state).toLowerCase().contains(q) ||
        (v.description).toLowerCase().contains(q) ||
        (v.jobCategory ?? '').toLowerCase().contains(q) ||
        (v.workAvailability ?? '').toLowerCase().contains(q)
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: CustomSearchBar(
            controller: _searchController,
            focusNode: _searchFocusNode,
            hintText: 'Search for vacancy, company, city, etc.',
            onChanged: (value) {
              setState(() {
                _filteredVacancies = _filterVacancies(value, _vacancies);
              });
              if (value.isEmpty) _fetchVacancies();
            },
            onSearch: () {
              _fetchVacancies(_searchController.text);
            },
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error.isNotEmpty
                  ? Center(child: Text(_error, style: const TextStyle(color: Colors.red)))
                  : _filteredVacancies.isEmpty
                      ? const Center(child: Text('No vacancies found', style: TextStyle(color: Colors.white70)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 8),
                          itemCount: _filteredVacancies.length,
                          itemBuilder: (context, index) {
                            final v = _filteredVacancies[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/detalle-vacancy',
                                    arguments: {
                                      'vacancyId': v.vacancyId,
                                      'origin': 'vacancies',
                                    },
                                  );
                                },
                                child: VacanteCard(
                                  titulo: v.vacancyTitle,
                                  subtitulo: v.enterpriseName ?? '',
                                  ubicacion: '${v.state}, ${v.city}',
                                  tiempo: v.workAvailability ?? '',
                                  fechaPublicacion: v.approvedAt != null ? DateTime.tryParse(v.approvedAt!) : null,
                                ),
                              ),
                            );
                          },
                        ),
        ),
      ],
    );
  }
}