import 'package:flutter/foundation.dart';
import '../models/patient.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';

class DocumentationService extends ChangeNotifier {
  // TODO: Add your AI API key here
  static const String _apiKey = 'YOUR_API_KEY_HERE';
  static const String _apiEndpoint = 'YOUR_AI_ENDPOINT_HERE';
  
  bool _isProcessing = false;
  final String _currentDraft = '';
  int _timeSavedMinutes = 0;
  
  bool get isProcessing => _isProcessing;
  String get currentDraft => _currentDraft;
  int get timeSavedMinutes => _timeSavedMinutes;

  Future<Visit> generateDocumentation({
    required Visit visit,
    required String transcript,
    required String patientContext,
  }) async {
    _isProcessing = true;
    notifyListeners();

    try {
      // Simulate AI processing
      await Future.delayed(const Duration(seconds: 2));

      // Mock AI response (replace with actual API call)
      final aiResponse = await _callAIService(transcript, patientContext);
      
      final privateNotes = _generatePrivateNotes(aiResponse, transcript);
      final patientSummary = _generatePatientSummary(aiResponse);
      
      _timeSavedMinutes = _calculateTimeSaved(transcript.length);

      final updatedVisit = visit.copyWith(
        privateNotes: privateNotes,
        patientSummary: patientSummary,
        timeSavedMinutes: _timeSavedMinutes,
        status: VisitStatus.draft,
      );

      _isProcessing = false;
      notifyListeners();

      return updatedVisit;
    } catch (e) {
      debugPrint('Error generating documentation: $e');
      _isProcessing = false;
      notifyListeners();
      return visit;
    }
  }

  Future<Map<String, dynamic>> _callAIService(
    String transcript,
    String patientContext,
  ) async {
    // MOCK IMPLEMENTATION
    // Replace this with actual API call to OpenAI/Claude
    
    /*
    // REAL IMPLEMENTATION EXAMPLE (OpenAI):
    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-4',
        'messages': [
          {
            'role': 'system',
            'content': 'You are a medical documentation assistant...'
          },
          {
            'role': 'user',
            'content': 'Context: $patientContext\n\nTranscript: $transcript'
          }
        ],
      }),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Parse response...
    }
    */

    // Mock response for demo
    return {
      'chiefComplaint': 'Patient reports persistent cough for 2 weeks',
      'hpi': 'Patient is a 45-year-old presenting with productive cough and mild fever.',
      'assessment': 'Likely acute bronchitis, rule out pneumonia',
      'differential': ['Acute bronchitis', 'Pneumonia', 'Post-viral cough'],
      'treatmentPlan': 'Prescribe azithromycin 500mg daily x5 days, encourage fluids and rest',
      'patientInstructions': 'Take your medication as prescribed. Drink plenty of fluids. Rest and avoid strenuous activity. Return if fever worsens or breathing becomes difficult.',
      'followUp': 'Follow up in 1 week if symptoms persist',
      'aiReasoning': 'Based on symptom duration and productive cough, most likely acute bronchitis. No fever reported, less likely pneumonia but cannot rule out without exam.',
    };
  }

  PrivateClinicalNotes _generatePrivateNotes(
    Map<String, dynamic> aiResponse,
    String rawTranscript,
  ) {
    final draftNotes = '''
CHIEF COMPLAINT: ${aiResponse['chiefComplaint']}

HISTORY OF PRESENT ILLNESS:
${aiResponse['hpi']}

ASSESSMENT:
${aiResponse['assessment']}

PLAN:
${aiResponse['treatmentPlan']}
''';

    return PrivateClinicalNotes(
      rawTranscript: rawTranscript,
      aiReasoning: aiResponse['aiReasoning'] ?? '',
      internalThoughts: '',
      draftNotes: draftNotes,
      differentialDiagnosis: List<String>.from(aiResponse['differential'] ?? []),
    );
  }

  PatientSafeSummary _generatePatientSummary(Map<String, dynamic> aiResponse) {
    return PatientSafeSummary(
      diagnosisSimplified: _simplifyDiagnosis(aiResponse['assessment'] ?? ''),
      treatmentPlan: aiResponse['treatmentPlan'] ?? '',
      medications: _extractMedications(aiResponse['treatmentPlan'] ?? ''),
      followUpInstructions: aiResponse['patientInstructions'] ?? '',
      followUpDate: _parseFollowUpDate(aiResponse['followUp'] ?? ''),
    );
  }

  String _simplifyDiagnosis(String medicalDiagnosis) {
    final simplifications = {
      'acute bronchitis': 'chest infection causing cough',
      'pneumonia': 'lung infection',
      'hypertension': 'high blood pressure',
      'diabetes mellitus': 'high blood sugar',
    };

    var simplified = medicalDiagnosis.toLowerCase();
    simplifications.forEach((medical, simple) {
      simplified = simplified.replaceAll(medical, simple);
    });

    return simplified.isEmpty ? medicalDiagnosis : simplified;
  }

  List<String> _extractMedications(String treatmentPlan) {
    final medications = <String>[];
    final medicationPattern = RegExp(r'(\w+)\s+(\d+mg)', caseSensitive: false);
    final matches = medicationPattern.allMatches(treatmentPlan);
    
    for (final match in matches) {
      medications.add('${match.group(1)} ${match.group(2)}');
    }
    
    return medications;
  }

  DateTime? _parseFollowUpDate(String followUpText) {
    if (followUpText.contains('1 week')) {
      return DateTime.now().add(const Duration(days: 7));
    } else if (followUpText.contains('2 weeks')) {
      return DateTime.now().add(const Duration(days: 14));
    } else if (followUpText.contains('1 month')) {
      return DateTime.now().add(const Duration(days: 30));
    }
    return null;
  }

  int _calculateTimeSaved(int transcriptLength) {
    final estimatedWords = transcriptLength ~/ 5;
    final manualMinutes = (estimatedWords / 40 * 3).ceil();
    const aiAssistedMinutes = 3;
    
    return (manualMinutes - aiAssistedMinutes).clamp(5, 20);
  }

  Future<Visit> approveAndSign(Visit visit) async {
    return visit.copyWith(status: VisitStatus.signed);
  }

 Map<String, int> getStatistics(List<Visit> visits) {
    final totalVisits = visits.length;
    final totalTimeSaved = visits.fold<int>(
      0,
      (sum, visit) => sum + visit.timeSavedMinutes,
    );
    final averageTimeSaved = totalVisits > 0 ? totalTimeSaved ~/ totalVisits : 0;

    return {
      'totalVisits': totalVisits,
      'totalTimeSaved': totalTimeSaved,
      'averageTimeSaved': averageTimeSaved,
    };
  }

 // ✅ Generate neutral clinical summary for transfer
  String _generateNeutralSummary(Visit visit) {
    final buffer = StringBuffer();

    if (visit.patientSummary.diagnosisSimplified.isNotEmpty) {
      buffer.writeln('PRIMARY CONCERN:');
      buffer.writeln(visit.patientSummary.diagnosisSimplified);
      buffer.writeln('');
    }

    if (visit.patientSummary.treatmentPlan.isNotEmpty) {
      buffer.writeln('CURRENT TREATMENT:');
      buffer.writeln(visit.patientSummary.treatmentPlan);
      buffer.writeln('');
    }

    if (visit.patientSummary.followUpInstructions.isNotEmpty) {
      buffer.writeln('FOLLOW-UP NOTES:');
      buffer.writeln(visit.patientSummary.followUpInstructions);
    }

    // Check if anything was written AFTER writing
    final result = buffer.toString().trim();
    if (result.isEmpty) {
      return 'No clinical summary available for this visit.';
    }

    return 'CLINICAL TRANSFER SUMMARY\nGenerated: ${DateTime.now().toLocal()}\n\n$result';
  }

  // ✅ Generate transfer note
  Future<TransferOfCareNote?> generateTransferNote(Visit visit) async {
    _isProcessing = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));

      final activeProblems = visit.privateNotes.differentialDiagnosis.isNotEmpty
          ? visit.privateNotes.differentialDiagnosis.take(3).toList()
          : ['No active problems recorded'];

      final currentMedications = visit.patientSummary.medications.isNotEmpty
          ? visit.patientSummary.medications
          : ['No current medications recorded'];

      final medicalSummary = _generateNeutralSummary(visit);

      final transferNote = TransferOfCareNote(
        medicalSummary: medicalSummary,
        activeProblems: activeProblems,
        currentMedications: currentMedications,
        generatedAt: DateTime.now(),
        doctorApproved: false,
        vitalSigns: '',
        patientRequested: false,
      );

      _isProcessing = false;
      notifyListeners();
} catch (e) {
  debugPrint('Error generating transfer note: $e');
  _isProcessing = false;
  notifyListeners();

  return TransferOfCareNote(
    medicalSummary: 'Error generating summary',
    activeProblems: ['Error occurred'],
    currentMedications: ['Error occurred'],
    vitalSigns: '',
    generatedAt: DateTime.now(),
    patientRequested: false,
    doctorApproved: false,
  );
}
  }
} // ← ONLY ONE closing brace for the class