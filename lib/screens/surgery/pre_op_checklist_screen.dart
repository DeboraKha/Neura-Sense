import 'package:flutter/material.dart';
import '../../models/patient.dart';
import '../../utils/app_theme.dart';

class PreOpChecklistScreen extends StatefulWidget {
  final Patient patient;

  const PreOpChecklistScreen({super.key, required this.patient});

  @override
  State<PreOpChecklistScreen> createState() => _PreOpChecklistScreenState();
}

class _PreOpChecklistScreenState extends State<PreOpChecklistScreen> {
  late PreOpChecklist _checklist;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checklist = PreOpChecklist();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _toggleItem(String item) {
    setState(() {
      switch (item) {
        case 'identity':
          _checklist.patientIdentityConfirmed = !_checklist.patientIdentityConfirmed;
          break;
        case 'allergies':
          _checklist.allergiesReviewed = !_checklist.allergiesReviewed;
          break;
        case 'consent':
          _checklist.consentSigned = !_checklist.consentSigned;
          break;
        case 'fasting':
          _checklist.fastingConfirmed = !_checklist.fastingConfirmed;
          break;
        case 'medications':
          _checklist.medicationsReviewed = !_checklist.medicationsReviewed;
          break;
        case 'equipment':
          _checklist.equipmentReady = !_checklist.equipmentReady;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final completionPercent = (_checklist.completedItems / 6 * 100).toInt();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-Op Checklist'),
        backgroundColor: DoctorRole.surgeon.color,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Patient header
          Container(
            padding: const EdgeInsets.all(20),
            color: DoctorRole.surgeon.color.withOpacity(0.08),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: DoctorRole.surgeon.color,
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
                            'Age ${widget.patient.age}',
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

                if (widget.patient.allergies.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.warningRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.warningRed,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppTheme.warningRed,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ALLERGIES',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.warningRed,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.patient.allergies.join(', '),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.warningRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Progress bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Checklist Progress',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '$completionPercent% Complete',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: DoctorRole.surgeon.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _checklist.completedItems / 6,
                        backgroundColor: AppTheme.lightGray,
                        valueColor: AlwaysStoppedAnimation(
                          _checklist.isComplete
                              ? AppTheme.successGreen
                              : DoctorRole.surgeon.color,
                        ),
                        minHeight: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Checklist items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildChecklistItem(
                  'Patient Identity Confirmed',
                  'Verify wristband matches patient records',
                  _checklist.patientIdentityConfirmed,
                  'identity',
                  Icons.badge,
                  isCritical: true,
                ),
                _buildChecklistItem(
                  'Allergies Reviewed',
                  'Confirm allergy information with patient',
                  _checklist.allergiesReviewed,
                  'allergies',
                  Icons.warning_amber_rounded,
                  isCritical: true,
                ),
                _buildChecklistItem(
                  'Consent Form Signed',
                  'Patient/guardian signature obtained',
                  _checklist.consentSigned,
                  'consent',
                  Icons.edit_document,
                  isCritical: true,
                ),
                _buildChecklistItem(
                  'Fasting Confirmed',
                  'NPO status verified (nothing by mouth)',
                  _checklist.fastingConfirmed,
                  'fasting',
                  Icons.no_meals,
                  isCritical: false,
                ),
                _buildChecklistItem(
                  'Medications Reviewed',
                  'Current medications documented',
                  _checklist.medicationsReviewed,
                  'medications',
                  Icons.medication,
                  isCritical: false,
                ),
                _buildChecklistItem(
                  'Equipment Ready',
                  'Surgical equipment prepared and sterilized',
                  _checklist.equipmentReady,
                  'equipment',
                  Icons.medical_services,
                  isCritical: false,
                ),

                const SizedBox(height: 24),

                // Additional notes
                const Text(
                  'Additional Notes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Add any additional notes here...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    _checklist.additionalNotes = value;
                  },
                ),
              ],
            ),
          ),

          // Complete button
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
                  onPressed: _checklist.isComplete
                      ? () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Checklist Complete'),
                              content: const Text(
                                'Pre-operative checklist has been completed. Ready to proceed?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('✓ Checklist saved successfully'),
                                        backgroundColor: AppTheme.successGreen,
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.successGreen,
                                  ),
                                  child: const Text('Confirm'),
                                ),
                              ],
                            ),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.check_circle),
                  label: Text(
                    _checklist.isComplete
                        ? 'Complete Checklist'
                        : 'Complete All Items (${_checklist.completedItems}/6)',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _checklist.isComplete
                        ? AppTheme.successGreen
                        : AppTheme.neutralGray,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(
    String title,
    String subtitle,
    bool isChecked,
    String itemKey,
    IconData icon, {
    required bool isCritical,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCritical && !isChecked
              ? AppTheme.warningRed.withOpacity(0.3)
              : AppTheme.lightGray,
          width: isCritical && !isChecked ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _toggleItem(itemKey),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isChecked
                        ? AppTheme.successGreen
                        : Colors.transparent,
                    border: Border.all(
                      color: isChecked
                          ? AppTheme.successGreen
                          : AppTheme.neutralGray,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: isChecked
                      ? const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (isCritical
                            ? AppTheme.warningRed
                            : AppTheme.primaryBlue)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: isCritical
                        ? AppTheme.warningRed
                        : AppTheme.primaryBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                decoration: isChecked
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isChecked
                                    ? AppTheme.neutralGray
                                    : AppTheme.darkGray,
                              ),
                            ),
                          ),
                          if (isCritical && !isChecked)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.warningRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'CRITICAL',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.warningRed,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.neutralGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}