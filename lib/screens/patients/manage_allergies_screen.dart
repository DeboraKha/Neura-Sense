import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/patient.dart';
import '../../services/patient_service.dart';
import '../../utils/app_theme.dart';

class ManageAllergiesScreen extends StatefulWidget {
  final Patient patient;

  const ManageAllergiesScreen({super.key, required this.patient});

  @override
  State<ManageAllergiesScreen> createState() => _ManageAllergiesScreenState();
}

class _ManageAllergiesScreenState extends State<ManageAllergiesScreen> {
  final _searchController = TextEditingController();
  final _customAllergyController = TextEditingController();
  List<String> _filteredCommonAllergies = [];

  final List<String> _commonAllergies = [
    'Penicillin',
    'Sulfa drugs',
    'Aspirin',
    'Ibuprofen',
    'Codeine',
    'Morphine',
    'Latex',
    'Peanuts',
    'Tree nuts',
    'Shellfish',
    'Eggs',
    'Milk',
    'Soy',
    'Wheat',
    'Contrast dye',
    'Bee stings',
    'Adhesive tape',
  ];

  @override
  void initState() {
    super.initState();
    _filteredCommonAllergies = _commonAllergies;
    _searchController.addListener(_filterAllergies);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customAllergyController.dispose();
    super.dispose();
  }

  void _filterAllergies() {
    setState(() {
      if (_searchController.text.isEmpty) {
        _filteredCommonAllergies = _commonAllergies;
      } else {
        _filteredCommonAllergies = _commonAllergies
            .where((allergy) => allergy
                .toLowerCase()
                .contains(_searchController.text.toLowerCase()))
            .toList();
      }
    });
  }

  Future<void> _addAllergy(String allergy) async {
    if (widget.patient.allergies.contains(allergy)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$allergy is already in the allergy list'),
          backgroundColor: AppTheme.warningRed,
        ),
      );
      return;
    }

    final patientService = Provider.of<PatientService>(context, listen: false);
    await patientService.addAllergy(widget.patient.id, allergy);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ Added $allergy to allergy list'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  Future<void> _removeAllergy(String allergy) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Allergy'),
        content: Text('Remove $allergy from allergy list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.warningRed,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final patientService = Provider.of<PatientService>(context, listen: false);
    await patientService.removeAllergy(widget.patient.id, allergy);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ Removed $allergy from allergy list'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  void _showAddCustomAllergyDialog() {
    _customAllergyController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Custom Allergy'),
        content: TextField(
          controller: _customAllergyController,
          decoration: const InputDecoration(
            hintText: 'Enter allergy name',
            prefixIcon: Icon(Icons.warning_amber_rounded),
          ),
          textCapitalization: TextCapitalization.words,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final allergy = _customAllergyController.text.trim();
              if (allergy.isNotEmpty) {
                Navigator.pop(context);
                _addAllergy(allergy);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final patientService = Provider.of<PatientService>(context);
    final patient = patientService.patients.firstWhere(
      (p) => p.id == widget.patient.id,
      orElse: () => widget.patient,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Allergies'),
      ),
      body: Column(
        children: [
          // Patient info
          Container(
            padding: const EdgeInsets.all(20),
            color: AppTheme.warningRed.withOpacity(0.05),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.warningRed,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.fullName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${patient.allergies.length} ${patient.allergies.length == 1 ? 'allergy' : 'allergies'}',
                        style: TextStyle(
                          color: AppTheme.neutralGray,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Current allergies
          if (patient.allergies.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppTheme.warningRed.withOpacity(0.08),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current Allergies',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: patient.allergies.map((allergy) {
                      return Chip(
                        label: Text(allergy),
                        backgroundColor: AppTheme.warningRed.withOpacity(0.1),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () => _removeAllergy(allergy),
                        labelStyle: const TextStyle(
                          color: AppTheme.warningRed,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],

          // Search bar
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search common allergies...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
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
            ),
          ),

          // Common allergies list
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Quick Add',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _showAddCustomAllergyDialog,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Custom'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_filteredCommonAllergies.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text(
                        'No matching allergies found',
                        style: TextStyle(color: AppTheme.neutralGray),
                      ),
                    ),
                  )
                else
                  ..._filteredCommonAllergies.map((allergy) {
                    final isAdded = patient.allergies.contains(allergy);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: isAdded ? null : () => _addAllergy(allergy),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isAdded
                                    ? AppTheme.successGreen
                                    : AppTheme.lightGray,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isAdded
                                      ? Icons.check_circle
                                      : Icons.add_circle_outline,
                                  color: isAdded
                                      ? AppTheme.successGreen
                                      : AppTheme.primaryBlue,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    allergy,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: isAdded
                                          ? AppTheme.successGreen
                                          : AppTheme.darkGray,
                                    ),
                                  ),
                                ),
                                if (isAdded)
                                  const Text(
                                    'Added',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.successGreen,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}