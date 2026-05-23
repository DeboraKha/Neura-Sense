import 'package:flutter/foundation.dart';
import '../models/patient.dart';

enum MessageRole { user, assistant }

class ChatMessage {
  final String content;
  final MessageRole role;
  final DateTime timestamp;
  final List<String> suggestions;

  ChatMessage({
    required this.content,
    required this.role,
    DateTime? timestamp,
    this.suggestions = const [],
  }) : timestamp = timestamp ?? DateTime.now();
}

class AIChatService extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  Patient? _currentPatient;
  bool _isTyping = false;

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;

  void setPatientContext(Patient patient) {
    _currentPatient = patient;
    _messages.clear();
    
    // Add context message
    _messages.add(ChatMessage(
      content: 'I have context for ${patient.fullName}, age ${patient.age}. I can help you with differential diagnoses, treatment plans, medication reviews, and more.',
      role: MessageRole.assistant,
      suggestions: [
        'Review this patient\'s medication list',
        'Check for potential drug interactions',
        'Summarize recent visit history',
      ],
    ));
    notifyListeners();
  }

  Future<void> sendMessage(String userMessage) async {
    // Add user message
    _messages.add(ChatMessage(
      content: userMessage,
      role: MessageRole.user,
    ));
    notifyListeners();

    // Show typing indicator
    _isTyping = true;
    notifyListeners();

    // Simulate AI response (in production, call your AI API)
    await Future.delayed(const Duration(seconds: 2));

    final response = _generateAIResponse(userMessage);
    
    _messages.add(ChatMessage(
      content: response.content,
      role: MessageRole.assistant,
      suggestions: response.suggestions,
    ));

    _isTyping = false;
    notifyListeners();
  }

  ChatMessage _generateAIResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();

    // Context-aware responses
    if (_currentPatient != null) {
      if (lowerMessage.contains('medication') || lowerMessage.contains('drug')) {
        final activeMeds = _currentPatient!.medications
            .where((m) => m.isActive)
            .map((m) => '${m.name} ${m.dosage}')
            .join(', ');

        return ChatMessage(
          content: activeMeds.isEmpty
              ? '${_currentPatient!.fullName} has no active medications on record.'
              : 'Current medications for ${_currentPatient!.fullName}:\n\n$activeMeds\n\nWould you like me to check for potential interactions?',
          role: MessageRole.assistant,
          suggestions: [
            'Check for drug interactions',
            'Review dosing guidelines',
            'Suggest alternatives',
          ],
        );
      }

      if (lowerMessage.contains('allerg')) {
        final allergies = _currentPatient!.allergies;
        return ChatMessage(
          content: allergies.isEmpty
              ? '${_currentPatient!.fullName} has no documented allergies.'
              : '⚠️ ALLERGIES for ${_currentPatient!.fullName}:\n\n${allergies.map((a) => '• $a').join('\n')}\n\nBe cautious when prescribing medications.',
          role: MessageRole.assistant,
          suggestions: [
            'Check medication contraindications',
            'Review alternative medications',
          ],
        );
      }

      if (lowerMessage.contains('visit') || lowerMessage.contains('history')) {
        final visitCount = _currentPatient!.visits.length;
        final lastVisit = visitCount > 0
            ? _currentPatient!.visits.last.visitDate.toString().substring(0, 10)
            : 'None';

        return ChatMessage(
          content: '${_currentPatient!.fullName} has $visitCount recorded visits.\n\nLast visit: $lastVisit\n\nWould you like me to summarize the recent visits?',
          role: MessageRole.assistant,
          suggestions: [
            'Summarize last visit',
            'Show visit timeline',
            'Check follow-up compliance',
          ],
        );
      }

      if (lowerMessage.contains('interaction')) {
        final activeMeds = _currentPatient!.medications
            .where((m) => m.isActive)
            .toList();

        if (activeMeds.isEmpty) {
          return ChatMessage(
            content: 'No active medications to check for interactions.',
            role: MessageRole.assistant,
          );
        }

        // Simulate interaction check
        final hasInteractions = activeMeds.length > 1;
        
        if (hasInteractions) {
          return ChatMessage(
            content: '⚠️ Potential drug interactions detected:\n\n'
                '• ${activeMeds[0].name} + ${activeMeds.length > 1 ? activeMeds[1].name : "other medications"}\n'
                '  Risk: Moderate\n'
                '  Action: Monitor patient closely\n\n'
                'This is a simulated analysis. Always verify with a drug interaction database.',
            role: MessageRole.assistant,
            suggestions: [
              'Review alternative medications',
              'Adjust dosages',
              'Monitor for side effects',
            ],
          );
        } else {
          return ChatMessage(
            content: '✓ No major drug interactions detected with current medications.',
            role: MessageRole.assistant,
          );
        }
      }
    }

    // General clinical queries
    if (lowerMessage.contains('differential') || lowerMessage.contains('diagnosis')) {
      return ChatMessage(
        content: 'For differential diagnosis, I need more context:\n\n• What are the presenting symptoms?\n• Patient age and sex?\n• Any relevant medical history?\n• Timeline of symptoms?\n\nProvide these details and I can suggest possible diagnoses to consider.',
        role: MessageRole.assistant,
        suggestions: [
          'Common causes of chest pain',
          'Differential for headache',
          'Abdominal pain workup',
        ],
      );
    }

    if (lowerMessage.contains('guideline') || lowerMessage.contains('protocol')) {
      return ChatMessage(
        content: 'I can help you find current clinical guidelines. What condition or treatment are you looking for?\n\nExamples:\n• Hypertension management (JNC/ACC/AHA)\n• Diabetes screening (ADA)\n• Antibiotic stewardship\n• Sepsis protocols',
        role: MessageRole.assistant,
        suggestions: [
          'Hypertension guidelines',
          'Diabetes management',
          'COPD treatment',
        ],
      );
    }

    if (lowerMessage.contains('chest pain')) {
      return ChatMessage(
        content: 'Differential diagnosis for chest pain:\n\n'
            '🔴 CRITICAL (Rule out first):\n'
            '• Acute coronary syndrome (MI, unstable angina)\n'
            '• Pulmonary embolism\n'
            '• Aortic dissection\n'
            '• Tension pneumothorax\n\n'
            '🟡 SERIOUS:\n'
            '• Pneumonia\n'
            '• Pericarditis\n'
            '• Esophageal rupture\n\n'
            '🟢 COMMON:\n'
            '• GERD\n'
            '• Musculoskeletal pain\n'
            '• Anxiety\n\n'
            'Initial workup: ECG, troponin, CXR, vitals',
        role: MessageRole.assistant,
        suggestions: [
          'ECG interpretation tips',
          'When to order troponin',
          'Risk stratification tools',
        ],
      );
    }

    if (lowerMessage.contains('hypertension') || lowerMessage.contains('blood pressure')) {
      return ChatMessage(
        content: 'Hypertension Management (ACC/AHA 2017):\n\n'
            '📊 Classification:\n'
            '• Normal: <120/80\n'
            '• Elevated: 120-129/<80\n'
            '• Stage 1: 130-139/80-89\n'
            '• Stage 2: ≥140/90\n\n'
            '💊 First-line agents:\n'
            '• ACE-I or ARB\n'
            '• Thiazide diuretic\n'
            '• CCB\n\n'
            '🎯 Goal: <130/80 for most patients',
        role: MessageRole.assistant,
        suggestions: [
          'Drug selection algorithm',
          'Resistant hypertension workup',
          'Secondary causes',
        ],
      );
    }

    if (lowerMessage.contains('diabetes') || lowerMessage.contains('blood sugar')) {
      return ChatMessage(
        content: 'Diabetes Management (ADA 2024):\n\n'
            '📊 Diagnostic criteria:\n'
            '• A1C ≥6.5%\n'
            '• Fasting glucose ≥126 mg/dL\n'
            '• 2-hr OGTT ≥200 mg/dL\n'
            '• Random glucose ≥200 + symptoms\n\n'
            '💊 First-line: Metformin\n'
            '🎯 A1C goal: <7% for most\n\n'
            'Consider SGLT2-i or GLP-1 RA if CVD/CKD present',
        role: MessageRole.assistant,
        suggestions: [
          'Medication algorithm',
          'Insulin initiation',
          'Complication screening',
        ],
      );
    }

    if (lowerMessage.contains('sepsis')) {
      return ChatMessage(
        content: '🚨 SEPSIS PROTOCOL (Surviving Sepsis 2021):\n\n'
            '⏱️ HOUR 1 BUNDLE:\n'
            '1. Measure lactate\n'
            '2. Obtain blood cultures before antibiotics\n'
            '3. Administer broad-spectrum antibiotics\n'
            '4. Begin rapid fluid resuscitation (30 mL/kg crystalloid)\n'
            '5. Apply vasopressors if hypotensive\n\n'
            '🎯 Goals:\n'
            '• MAP ≥65 mmHg\n'
            '• Lactate <2 mmol/L\n'
            '• Urine output ≥0.5 mL/kg/hr',
        role: MessageRole.assistant,
        suggestions: [
          'Antibiotic selection',
          'Vasopressor choices',
          'Fluid management',
        ],
      );
    }

    // Default response
    return ChatMessage(
      content: 'I\'m your AI clinical assistant. I can help with:\n\n'
          '• Differential diagnoses\n'
          '• Drug interactions\n'
          '• Treatment guidelines\n'
          '• Patient history reviews\n'
          '• Medication management\n\n'
          '💡 Tip: Be specific with your questions for better suggestions.\n\n'
          '⚠️ Remember: AI suggests, you decide. Always verify recommendations.',
      role: MessageRole.assistant,
      suggestions: [
        'Ask about differential diagnosis',
        'Check drug interactions',
        'Review treatment guidelines',
      ],
    );
  }

  void clearHistory() {
    _messages.clear();
    _currentPatient = null;
    notifyListeners();
  }
}