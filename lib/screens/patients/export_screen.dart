import 'package:flutter/material.dart';
import '../../models/patient.dart';
import '../../utils/app_theme.dart';

class ExportScreen extends StatefulWidget {
  final Patient patient;

  const ExportScreen({super.key, required this.patient});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  String _selectedExportType = 'Patient Summary';
  bool _isExporting = false;

  final List<ExportOption> _exportOptions = [
    ExportOption(
      type: 'Patient Summary',
      description: 'Complete patient overview with all medical history',
      icon: Icons.description,
      color: AppTheme.primaryBlue,
      includes: [
        'Patient demographics',
        'Medical history',
        'Current medications',
        'Allergies',
        'Recent visits',
      ],
    ),
    ExportOption(
      type: 'Transfer Note',
      description: 'Neutral clinical summary for transfer of care',
      icon: Icons.send,
      color: AppTheme.accentTeal,
      includes: [
        'Clinical summary',
        'Active problems',
        'Current medications',
        'No subjective opinions',
        'HIPAA compliant',
      ],
    ),
    ExportOption(
      type: 'Patient Instructions',
      description: 'Patient-friendly care instructions',
      icon: Icons.assignment,
      color: AppTheme.secondaryBlue,
      includes: [
        'Medication instructions',
        'Follow-up appointments',
        'Lifestyle recommendations',
        'Warning signs',
        'Contact information',
      ],
    ),
  ];

  Future<void> _exportData() async {
    setState(() => _isExporting = true);

    // Simulate export process
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isExporting = false);

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppTheme.successGreen),
              SizedBox(width: 10),
              Text('Export Complete'),
            ],
          ),
          content: Text(
            '$_selectedExportType for ${widget.patient.fullName} has been generated.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✓ File saved to Downloads'),
                    backgroundColor: AppTheme.successGreen,
                  ),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('Download'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedOption = _exportOptions.firstWhere(
      (opt) => opt.type == _selectedExportType,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Patient Data'),
      ),
      body: Column(
        children: [
          // Patient info
          Container(
            padding: const EdgeInsets.all(20),
            color: AppTheme.primaryBlue.withOpacity(0.05),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryBlue, AppTheme.secondaryBlue],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      widget.patient.firstName[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.patient.fullName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Age ${widget.patient.age} • ${widget.patient.visits.length} visits',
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

          // Export options
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Select Export Type',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                ..._exportOptions.map((option) {
                  final isSelected = _selectedExportType == option.type;
                  return _buildExportOptionCard(option, isSelected);
                }),

                const SizedBox(height: 24),

                // Preview section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selectedOption.color.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selectedOption.color.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            color: selectedOption.color,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'What\'s Included',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: selectedOption.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...selectedOption.includes.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: selectedOption.color,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Export button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isExporting ? null : _exportData,
                  icon: _isExporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.download),
                  label: Text(
                    _isExporting ? 'Generating...' : 'Export $_selectedExportType',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selectedOption.color,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOptionCard(ExportOption option, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            setState(() => _selectedExportType = option.type);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? option.color
                    : AppTheme.lightGray,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: option.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    option.icon,
                    color: option.color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.type,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: isSelected ? option.color : AppTheme.darkGray,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.neutralGray,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: option.color,
                    size: 28,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ExportOption {
  final String type;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> includes;

  ExportOption({
    required this.type,
    required this.description,
    required this.icon,
    required this.color,
    required this.includes,
  });
}