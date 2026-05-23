import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/patient_service.dart';
import '../../models/patient.dart';
import '../../utils/app_theme.dart';

class EmotionalAnalysisScreen extends StatefulWidget {
  const EmotionalAnalysisScreen({super.key});

  @override
  State<EmotionalAnalysisScreen> createState() =>
      _EmotionalAnalysisScreenState();
}

class _EmotionalAnalysisScreenState extends State<EmotionalAnalysisScreen> {
  Patient? _selectedPatient;
  bool _isAnalyzing = false;

  // Simulated emotional data
  final Map<String, double> _emotionalTones = {
    'Joy': 0.45,
    'Sadness': 0.25,
    'Fear': 0.15,
    'Anger': 0.10,
    'Neutral': 0.05,
  };

  final Map<String, int> _keywordFrequency = {
    'anxious': 12,
    'happy': 8,
    'worried': 15,
    'calm': 5,
    'stressed': 18,
    'hopeful': 7,
  };

  Future<void> _runAnalysis() async {
    setState(() => _isAnalyzing = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isAnalyzing = false);
  }

  @override
  Widget build(BuildContext context) {
    final patientService = Provider.of<PatientService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emotional Analysis'),
        backgroundColor: DoctorRole.psychologist.color,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Disclaimer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.processingYellow.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.processingYellow.withOpacity(0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppTheme.processingYellow,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Decision Support Tool: This analysis provides insights only. Final clinical judgment rests with you.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.processingYellow.withOpacity(0.9),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Patient selector
            const Text(
              'Select Patient',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (patientService.patients.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppTheme.lightGray.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    'No patients available',
                    style: TextStyle(color: AppTheme.neutralGray),
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.lightGray),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Patient>(
                    value: _selectedPatient,
                    isExpanded: true,
                    hint: const Text('Choose a patient...'),
                    items: patientService.patients.map((patient) {
                      return DropdownMenuItem(
                        value: patient,
                        child: Text(patient.fullName),
                      );
                    }).toList(),
                    onChanged: (patient) {
                      setState(() {
                        _selectedPatient = patient;
                      });
                    },
                  ),
                ),
              ),

            if (_selectedPatient != null) ...[
              const SizedBox(height: 24),

              // Run analysis button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isAnalyzing ? null : _runAnalysis,
                  icon: _isAnalyzing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.psychology),
                  label: Text(
                    _isAnalyzing ? 'Analyzing...' : 'Run Emotional Analysis',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DoctorRole.psychologist.color,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Results
              const Text(
                '📊 Emotional Tone Analysis',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              ..._emotionalTones.entries.map((entry) {
                return _buildEmotionBar(
                  entry.key,
                  entry.value,
                  _getEmotionColor(entry.key),
                );
              }),

              const SizedBox(height: 32),

              // Keyword frequency
              const Text(
                '🔑 Keyword Frequency',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _keywordFrequency.entries.map((entry) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: DoctorRole.psychologist.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: DoctorRole.psychologist.color.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          entry.key,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: DoctorRole.psychologist.color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: DoctorRole.psychologist.color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${entry.value}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              // Stress level
              const Text(
                '⚠️ Overall Stress Level',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.lightGray),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Detected Level:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '7.2 / 10',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.warningRed,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: 0.72,
                        backgroundColor: AppTheme.lightGray,
                        valueColor: const AlwaysStoppedAnimation(
                          AppTheme.warningRed,
                        ),
                        minHeight: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.warningRed.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '⚠️ Elevated stress indicators detected. Consider stress management techniques.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.warningRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmotionBar(String label, double value, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(value * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }

  Color _getEmotionColor(String emotion) {
    switch (emotion) {
      case 'Joy':
        return const Color(0xFFFFA726);
      case 'Sadness':
        return const Color(0xFF42A5F5);
      case 'Fear':
        return const Color(0xFF8B5CF6);
      case 'Anger':
        return AppTheme.warningRed;
      default:
        return AppTheme.neutralGray;
    }
  }
}