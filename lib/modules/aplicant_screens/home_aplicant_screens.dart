import 'package:flutter/material.dart';
import '../../../widgets/cards/card_personalizada.dart';
import '../../../widgets/custom_search_bar.dart';
import '../../../widgets/cards/vacante_card.dart';
import '../../../services/search_vacancies.dart';

class HomeVacanciesScreen extends StatelessWidget {
  const HomeVacanciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeVacanciesContent();
  }
}

class HomeVacanciesContent extends StatefulWidget {
  const HomeVacanciesContent({super.key});

  @override
  State<HomeVacanciesContent> createState() => _HomeVacanciesContentState();
}

class _HomeVacanciesContentState extends State<HomeVacanciesContent> {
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
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: SizedBox(
            width: double.infinity,
            height: 180,
            child: CardPersonalizada(
              onTap: () {
                // Acción del botón Explore
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent jobs',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Se eliminó el botón See all
            ],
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
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
                                      'origin': 'home',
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