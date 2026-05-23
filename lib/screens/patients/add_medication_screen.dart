import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/patient.dart';
import '../../services/patient_service.dart';
import '../../utils/app_theme.dart';

class AddMedicationScreen extends StatefulWidget {
  final Patient patient;

  const AddMedicationScreen({super.key, required this.patient});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _medicationController = TextEditingController();
  final _dosageController = TextEditingController();
  final _instructionsController = TextEditingController();
  
  DateTime? _startDate;
  DateTime? _endDate;
  String _frequency = 'Once daily';
  bool _isLoading = false;
  final List<String> _allergyWarnings = [];

  final List<String> _commonMedications = [
    'Lisinopril 10mg', 'Metformin 500mg', 'Atorvastatin 20mg',
    'Amlodipine 5mg', 'Omeprazole 20mg', 'Levothyroxine 50mcg',
    'Albuterol inhaler', 'Gabapentin 300mg', 'Hydrochlorothiazide 25mg',
    'Sertraline 50mg', 'Ibuprofen 200mg', 'Acetaminophen 500mg',
    'Aspirin 81mg', 'Amoxicillin 500mg', 'Azithromycin 250mg',
  ];

  final List<String> _frequencyOptions = [
    'Once daily', 'Twice daily', 'Three times daily', 'Four times daily',
    'Every 4 hours', 'Every 6 hours', 'Every 8 hours', 'Every 12 hours',
    'As needed', 'Weekly',
  ];

  @override
  void dispose() {
    _medicationController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _checkAllergyWarnings(String medication) {
    setState(() {
      _allergyWarnings.clear();
      final medLower = medication.toLowerCase();
      
      for (var allergy in widget.patient.allergies) {
        final allergyLower = allergy.toLowerCase();
        
        if (medLower.contains(allergyLower)) {
          _allergyWarnings.add('⚠️ CRITICAL: Contains $allergy (known allergy)');
          continue;
        }
        
        if (allergyLower.contains('penicillin')) {
          if (medLower.contains('amoxicillin') || medLower.contains('ampicillin') || medLower.contains('cephalexin')) {
            _allergyWarnings.add('⚠️ WARNING: May cross-react with penicillin allergy');
          }
        }
        
        if (allergyLower.contains('sulfa')) {
          if (medLower.contains('sulfamethoxazole') || medLower.contains('trimethoprim')) {
            _allergyWarnings.add('⚠️ WARNING: May cross-react with sulfa allergy');
          }
        }
        
        if (allergyLower.contains('aspirin')) {
          if (medLower.contains('ibuprofen') || medLower.contains('naproxen')) {
            _allergyWarnings.add('⚠️ WARNING: NSAIDs may cross-react with aspirin allergy');
          }
        }
      }
    });
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _startDate = date);
  }

  Future<void> _selectEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (date != null) setState(() => _endDate = date);
  }

  Future<void> _saveMedication() async {
    if (!_formKey.currentState!.validate()) return;

    if (_allergyWarnings.any((w) => w.contains('CRITICAL'))) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppTheme.warningRed),
              SizedBox(width: 10),
              Text('Critical Allergy Warning'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('This medication may cause a serious allergic reaction:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ..._allergyWarnings.map((warning) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(warning, style: const TextStyle(color: AppTheme.warningRed)),
                  )),
              const SizedBox(height: 12),
              const Text('Are you sure you want to prescribe this medication?'),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warningRed),
              child: const Text('Override Warning'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() => _isLoading = true);
    try {
      final patientService = Provider.of<PatientService>(context, listen: false);
      await patientService.addMedication(
        patientId: widget.patient.id,
        name: _medicationController.text.trim(),
        dosage: _dosageController.text.trim(),
        frequency: _frequency,
        startDate: _startDate ?? DateTime.now(),
        endDate: _endDate,
        instructions: _instructionsController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Medication added successfully'), backgroundColor: AppTheme.successGreen),
        );
      }
    } catch (e) {
       // Added error handling for safety
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: AppTheme.warningRed),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Medication')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Patient: ${widget.patient.fullName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  if (widget.patient.allergies.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, size: 16, color: AppTheme.warningRed),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('Allergies: ${widget.patient.allergies.join(', ')}', 
                            style: const TextStyle(fontSize: 13, color: AppTheme.warningRed, fontWeight: FontWeight.w500)),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Medication Name *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Autocomplete<String>(
              optionsBuilder: (textEditingValue) {
                if (textEditingValue.text.isEmpty) return const Iterable<String>.empty();
                return _commonMedications.where((med) => med.toLowerCase().contains(textEditingValue.text.toLowerCase()));
              },
              onSelected: (selection) {
                _medicationController.text = selection;
                _checkAllergyWarnings(selection);
              },
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                // Keep the internal Autocomplete controller and our external controller synced
                if (controller.text != _medicationController.text && _medicationController.text.isNotEmpty) {
                   controller.text = _medicationController.text;
                }
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    hintText: 'Start typing medication name...',
                    prefixIcon: Icon(Icons.medication),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  onChanged: (val) {
                    _medicationController.text = val;
                    _checkAllergyWarnings(val);
                  },
                );
              },
            ),
            if (_allergyWarnings.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.warningRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.warningRed, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: AppTheme.warningRed),
                        SizedBox(width: 8),
                        Text('ALLERGY WARNINGS', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.warningRed)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._allergyWarnings.map((warning) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(warning, style: const TextStyle(fontSize: 13, color: AppTheme.warningRed, fontWeight: FontWeight.w500)),
                    )),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            const Text('Dosage *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(hintText: 'e.g., 10mg, 1 tablet', prefixIcon: Icon(Icons.science)),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 20),
            const Text('Frequency *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _frequency,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.schedule)),
              items: _frequencyOptions.map((freq) => DropdownMenuItem(value: freq, child: Text(freq))).toList(),
              onChanged: (value) { if (value != null) setState(() => _frequency = value); },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Start Date', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _selectStartDate,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(border: Border.all(color: AppTheme.lightGray), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 18),
                              const SizedBox(width: 8),
                              Text(_startDate != null ? '${_startDate!.month}/${_startDate!.day}/${_startDate!.year}' : 'Select date'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('End Date (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _selectEndDate,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(border: Border.all(color: AppTheme.lightGray), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 18),
                              const SizedBox(width: 8),
                              Text(_endDate != null ? '${_endDate!.month}/${_endDate!.day}/${_endDate!.year}' : 'Select date'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Instructions (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _instructionsController,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'e.g., Take with food, avoid alcohol'),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveMedication,
                icon: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.add),
                label: const Text('Add Medication'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}