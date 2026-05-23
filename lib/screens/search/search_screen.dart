import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/patient_service.dart';
import '../../models/patient.dart';
import '../../utils/app_theme.dart';
import '../patients/patient_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterType = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patientService = Provider.of<PatientService>(context);
    
    final searchResults = _performSearch(patientService);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search patients, visits, medications...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppTheme.lightGray.withOpacity(0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),

          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _filterType == 'All',
                    onSelected: (_) {
                      setState(() => _filterType = 'All');
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Patients'),
                    selected: _filterType == 'Patients',
                    onSelected: (_) {
                      setState(() => _filterType = 'Patients');
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Visits'),
                    selected: _filterType == 'Visits',
                    onSelected: (_) {
                      setState(() => _filterType = 'Visits');
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Medications'),
                    selected: _filterType == 'Medications',
                    onSelected: (_) {
                      setState(() => _filterType = 'Medications');
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Results count
          if (_searchQuery.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${searchResults.length} results',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.neutralGray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

          const SizedBox(height: 12),

          // Results list
          Expanded(
            child: _searchQuery.isEmpty
                ? _buildEmptyState()
                : searchResults.isEmpty
                    ? _buildNoResults()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: searchResults.length,
                        itemBuilder: (context, index) {
                          return _buildResultCard(
                            context,
                            searchResults[index],
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  List<SearchResult> _performSearch(PatientService patientService) {
    if (_searchQuery.isEmpty) return [];

    final results = <SearchResult>[];
    final query = _searchQuery.toLowerCase();

    for (var patient in patientService.patients) {
      // Search patients
      if (_filterType == 'All' || _filterType == 'Patients') {
        if (patient.fullName.toLowerCase().contains(query) ||
            patient.firstName.toLowerCase().contains(query) ||
            patient.lastName.toLowerCase().contains(query)) {
          results.add(SearchResult(
            type: SearchResultType.patient,
            title: patient.fullName,
            subtitle: 'Age ${patient.age} • ${patient.visits.length} visits',
            patient: patient,
            icon: Icons.person,
            color: AppTheme.primaryBlue,
          ));
        }
      }

      // Search visits
      if (_filterType == 'All' || _filterType == 'Visits') {
        for (var visit in patient.visits) {
          final summary = visit.patientSummary;
          if (summary.diagnosisSimplified.toLowerCase().contains(query) ||
              summary.treatmentPlan.toLowerCase().contains(query)) {
            results.add(SearchResult(
              type: SearchResultType.visit,
              title: 'Visit - ${visit.visitDate.toString().substring(0, 10)}',
              subtitle: '${patient.fullName} • ${summary.diagnosisSimplified}',
              patient: patient,
              visit: visit,
              icon: Icons.medical_services,
              color: AppTheme.secondaryBlue,
            ));
          }
        }
      }

      // Search medications
      if (_filterType == 'All' || _filterType == 'Medications') {
        for (var med in patient.medications) {
          if (med.name.toLowerCase().contains(query)) {
            results.add(SearchResult(
              type: SearchResultType.medication,
              title: med.name,
              subtitle: '${patient.fullName} • ${med.dosage} ${med.frequency}',
              patient: patient,
              medication: med,
              icon: Icons.medication,
              color: AppTheme.accentTeal,
            ));
          }
        }
      }
    }

    return results;
  }

  Widget _buildResultCard(BuildContext context, SearchResult result) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            // Navigate to patient details
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PatientDetailsScreen(patient: result.patient),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.lightGray),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: result.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    result.icon,
                    color: result.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result.subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.neutralGray,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppTheme.neutralGray,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search,
                size: 64,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Search Everything',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Find patients, visits, and medications\nquickly and easily',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.neutralGray,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _buildSuggestionChip('Patient names'),
                _buildSuggestionChip('Medications'),
                _buildSuggestionChip('Diagnoses'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String label) {
    return Chip(
      label: Text(label),
      backgroundColor: AppTheme.primaryBlue.withOpacity(0.08),
      labelStyle: const TextStyle(
        color: AppTheme.primaryBlue,
        fontSize: 12,
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppTheme.neutralGray.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Results Found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Try a different search term\nor adjust your filters',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.neutralGray,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum SearchResultType { patient, visit, medication }

class SearchResult {
  final SearchResultType type;
  final String title;
  final String subtitle;
  final Patient patient;
  final Visit? visit;
  final Medication? medication;
  final IconData icon;
  final Color color;

  SearchResult({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.patient,
    this.visit,
    this.medication,
    required this.icon,
    required this.color,
  });
}