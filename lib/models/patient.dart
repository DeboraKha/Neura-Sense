import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';

enum VisibilityLayer {
  privateNotes,      // Layer 1: Doctor-only
  patientSafe,       // Layer 2: Patient can see
  transferOfCare     // Layer 3: Shared with other doctors
}

class Patient {
  final String id;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
  final String? profileImagePath;
  final List<String> allergies;
  final List<Medication> medications;
  final List<Visit> visits;
  final DateTime createdAt;
  final DateTime updatedAt;

  Patient({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    this.profileImagePath,
    required this.allergies,
    required this.medications,
    required this.visits,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
  
  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month || 
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  factory Patient.create({
    required String firstName,
    required String lastName,
    required DateTime dateOfBirth,
    List<String>? allergies,
  }) {
    return Patient(
      id: const Uuid().v4(),
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      allergies: allergies ?? [],
      medications: [],
      visits: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Patient copyWith({
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    String? profileImagePath,
    List<String>? allergies,
    List<Medication>? medications,
    List<Visit>? visits,
  }) {
    return Patient(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      visits: visits ?? this.visits,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'profileImagePath': profileImagePath,
      'allergies': allergies,
      'medications': medications.map((m) => m.toJson()).toList(),
      'visits': visits.map((v) => v.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      profileImagePath: json['profileImagePath'],
      allergies: List<String>.from(json['allergies'] ?? []),
      medications: (json['medications'] as List?)
          ?.map((m) => Medication.fromJson(m))
          .toList() ?? [],
      visits: (json['visits'] as List?)
          ?.map((v) => Visit.fromJson(v))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

class Medication {
  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final String prescribingDoctor;
  final String? notes;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.prescribingDoctor,
    this.notes,
  });

  bool get isActive => endDate == null || endDate!.isAfter(DateTime.now());

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'prescribingDoctor': prescribingDoctor,
      'notes': notes,
    };
  }

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['id'],
      name: json['name'],
      dosage: json['dosage'],
      frequency: json['frequency'],
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      prescribingDoctor: json['prescribingDoctor'],
      notes: json['notes'],
    );
  }
}

class Visit {
  final String id;
  final String patientId;
  final DateTime visitDate;
  final String doctorId;
  final String doctorName;
  
  // Layer 1: Private Clinical Notes (Doctor-Only)
  final PrivateClinicalNotes privateNotes;
  
  // Layer 2: Patient-Safe Summary
  final PatientSafeSummary patientSummary;
  
  // Layer 3: Transfer-of-Care (requires approval)
  final TransferOfCareNote? transferNote;
  final bool transferApproved;
  
  final int durationMinutes;
  final int timeSavedMinutes;
  final VisitStatus status;

  Visit({
    required this.id,
    required this.patientId,
    required this.visitDate,
    required this.doctorId,
    required this.doctorName,
    required this.privateNotes,
    required this.patientSummary,
    this.transferNote,
    this.transferApproved = false,
    required this.durationMinutes,
    this.timeSavedMinutes = 0,
    this.status = VisitStatus.draft,
  });

  factory Visit.create({
    required String patientId,
    required String doctorId,
    required String doctorName,
  }) {
    final now = DateTime.now();
    return Visit(
      id: const Uuid().v4(),
      patientId: patientId,
      visitDate: now,
      doctorId: doctorId,
      doctorName: doctorName,
      privateNotes: PrivateClinicalNotes.empty(),
      patientSummary: PatientSafeSummary.empty(),
      durationMinutes: 0,
      status: VisitStatus.inProgress,
    );
  }

  Visit copyWith({
    PrivateClinicalNotes? privateNotes,
    PatientSafeSummary? patientSummary,
    TransferOfCareNote? transferNote,
    bool? transferApproved,
    int? durationMinutes,
    int? timeSavedMinutes,
    VisitStatus? status,
  }) {
    return Visit(
      id: id,
      patientId: patientId,
      visitDate: visitDate,
      doctorId: doctorId,
      doctorName: doctorName,
      privateNotes: privateNotes ?? this.privateNotes,
      patientSummary: patientSummary ?? this.patientSummary,
      transferNote: transferNote ?? this.transferNote,
      transferApproved: transferApproved ?? this.transferApproved,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      timeSavedMinutes: timeSavedMinutes ?? this.timeSavedMinutes,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'visitDate': visitDate.toIso8601String(),
      'doctorId': doctorId,
      'doctorName': doctorName,
      'privateNotes': privateNotes.toJson(),
      'patientSummary': patientSummary.toJson(),
      'transferNote': transferNote?.toJson(),
      'transferApproved': transferApproved,
      'durationMinutes': durationMinutes,
      'timeSavedMinutes': timeSavedMinutes,
      'status': status.toString(),
    };
  }

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      id: json['id'],
      patientId: json['patientId'],
      visitDate: DateTime.parse(json['visitDate']),
      doctorId: json['doctorId'],
      doctorName: json['doctorName'],
      privateNotes: PrivateClinicalNotes.fromJson(json['privateNotes']),
      patientSummary: PatientSafeSummary.fromJson(json['patientSummary']),
      transferNote: json['transferNote'] != null 
          ? TransferOfCareNote.fromJson(json['transferNote']) 
          : null,
      transferApproved: json['transferApproved'] ?? false,
      durationMinutes: json['durationMinutes'],
      timeSavedMinutes: json['timeSavedMinutes'] ?? 0,
      status: VisitStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => VisitStatus.draft,
      ),
    );
  }
}

enum VisitStatus {
  inProgress,
  draft,
  completed,
  signed
}

// Layer 1: Private Clinical Notes (Doctor-Only)
class PrivateClinicalNotes {
  final String rawTranscript;
  final String aiReasoning;
  final String internalThoughts;
  final String draftNotes;
  final List<String> differentialDiagnosis;

  PrivateClinicalNotes({
    required this.rawTranscript,
    required this.aiReasoning,
    required this.internalThoughts,
    required this.draftNotes,
    required this.differentialDiagnosis,
  });

  factory PrivateClinicalNotes.empty() {
    return PrivateClinicalNotes(
      rawTranscript: '',
      aiReasoning: '',
      internalThoughts: '',
      draftNotes: '',
      differentialDiagnosis: [],
    );
  }

  PrivateClinicalNotes copyWith({
    String? rawTranscript,
    String? aiReasoning,
    String? internalThoughts,
    String? draftNotes,
    List<String>? differentialDiagnosis,
  }) {
    return PrivateClinicalNotes(
      rawTranscript: rawTranscript ?? this.rawTranscript,
      aiReasoning: aiReasoning ?? this.aiReasoning,
      internalThoughts: internalThoughts ?? this.internalThoughts,
      draftNotes: draftNotes ?? this.draftNotes,
      differentialDiagnosis: differentialDiagnosis ?? this.differentialDiagnosis,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rawTranscript': rawTranscript,
      'aiReasoning': aiReasoning,
      'internalThoughts': internalThoughts,
      'draftNotes': draftNotes,
      'differentialDiagnosis': differentialDiagnosis,
    };
  }

  factory PrivateClinicalNotes.fromJson(Map<String, dynamic> json) {
    return PrivateClinicalNotes(
      rawTranscript: json['rawTranscript'] ?? '',
      aiReasoning: json['aiReasoning'] ?? '',
      internalThoughts: json['internalThoughts'] ?? '',
      draftNotes: json['draftNotes'] ?? '',
      differentialDiagnosis: List<String>.from(json['differentialDiagnosis'] ?? []),
    );
  }
}

// Layer 2: Patient-Safe Summary
class PatientSafeSummary {
  final String diagnosisSimplified;
  final String treatmentPlan;
  final List<String> medications;
  final String followUpInstructions;
  final DateTime? followUpDate;

  PatientSafeSummary({
    required this.diagnosisSimplified,
    required this.treatmentPlan,
    required this.medications,
    required this.followUpInstructions,
    this.followUpDate,
  });

  factory PatientSafeSummary.empty() {
    return PatientSafeSummary(
      diagnosisSimplified: '',
      treatmentPlan: '',
      medications: [],
      followUpInstructions: '',
    );
  }

  PatientSafeSummary copyWith({
    String? diagnosisSimplified,
    String? treatmentPlan,
    List<String>? medications,
    String? followUpInstructions,
    DateTime? followUpDate,
  }) {
    return PatientSafeSummary(
      diagnosisSimplified: diagnosisSimplified ?? this.diagnosisSimplified,
      treatmentPlan: treatmentPlan ?? this.treatmentPlan,
      medications: medications ?? this.medications,
      followUpInstructions: followUpInstructions ?? this.followUpInstructions,
      followUpDate: followUpDate ?? this.followUpDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diagnosisSimplified': diagnosisSimplified,
      'treatmentPlan': treatmentPlan,
      'medications': medications,
      'followUpInstructions': followUpInstructions,
      'followUpDate': followUpDate?.toIso8601String(),
    };
  }

  factory PatientSafeSummary.fromJson(Map<String, dynamic> json) {
    return PatientSafeSummary(
      diagnosisSimplified: json['diagnosisSimplified'] ?? '',
      treatmentPlan: json['treatmentPlan'] ?? '',
      medications: List<String>.from(json['medications'] ?? []),
      followUpInstructions: json['followUpInstructions'] ?? '',
      followUpDate: json['followUpDate'] != null 
          ? DateTime.parse(json['followUpDate']) 
          : null,
    );
  }
}

// Layer 3: Transfer-of-Care Mode
class TransferOfCareNote {
  final String medicalSummary;
  final List<String> activeProblems;
  final List<String> currentMedications;
  final String vitalSigns;
  final DateTime generatedAt;
  final bool patientRequested;
  final bool doctorApproved;

  TransferOfCareNote({
    required this.medicalSummary,
    required this.activeProblems,
    required this.currentMedications,
    required this.vitalSigns,
    required this.generatedAt,
    this.patientRequested = false,
    this.doctorApproved = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'medicalSummary': medicalSummary,
      'activeProblems': activeProblems,
      'currentMedications': currentMedications,
      'vitalSigns': vitalSigns,
      'generatedAt': generatedAt.toIso8601String(),
      'patientRequested': patientRequested,
      'doctorApproved': doctorApproved,
    };
  }

  factory TransferOfCareNote.fromJson(Map<String, dynamic> json) {
    return TransferOfCareNote(
      medicalSummary: json['medicalSummary'],
      activeProblems: List<String>.from(json['activeProblems']),
      currentMedications: List<String>.from(json['currentMedications']),
      vitalSigns: json['vitalSigns'],
      generatedAt: DateTime.parse(json['generatedAt']),
      patientRequested: json['patientRequested'] ?? false,
      doctorApproved: json['doctorApproved'] ?? false,
    );
  }
}

// ============================================================================
// ROLE-BASED SYSTEM MODELS
// ============================================================================

enum DoctorRole {
  admin,
  generalDoctor,
  psychologist,
  surgeon,
}

extension DoctorRoleExtension on DoctorRole {
  String get displayName {
    switch (this) {
      case DoctorRole.admin:
        return 'System Administrator';
      case DoctorRole.generalDoctor:
        return 'General Medicine';
      case DoctorRole.psychologist:
        return 'Psychological Support';
      case DoctorRole.surgeon:
        return 'Surgical Support';
    }
  }

  IconData get icon {
    switch (this) {
      case DoctorRole.admin:
        return Icons.admin_panel_settings;
      case DoctorRole.generalDoctor:
        return Icons.medical_services;
      case DoctorRole.psychologist:
        return Icons.psychology;
      case DoctorRole.surgeon:
        return Icons.healing;
    }
  }

  Color get color {
    switch (this) {
      case DoctorRole.admin:
        return const Color(0xFF6366F1);
      case DoctorRole.generalDoctor:
        return const Color(0xFF2E5EAA);
      case DoctorRole.psychologist:
        return const Color(0xFF8B5CF6);
      case DoctorRole.surgeon:
        return const Color(0xFFE53935);
    }
  }

  List<String> get availableFeatures {
    switch (this) {
      case DoctorRole.admin:
        return ['user_management', 'system_settings', 'analytics'];
      case DoctorRole.generalDoctor:
        return [
          'patient_history',
          'allergy_alerts',
          'live_transcription',
          'visit_summary',
          'medication_review',
        ];
      case DoctorRole.psychologist:
        return [
          'emotional_analysis',
          'stress_indicators',
          'keyword_frequency',
          'emotional_trends',
          'session_notes',
        ];
      case DoctorRole.surgeon:
        return [
          'pre_op_checklist',
          'allergy_warnings',
          'procedure_notes',
          'surgical_history',
        ];
    }
  }
}

// ============================================================================
// PSYCHOLOGICAL SUPPORT MODULE
// ============================================================================

class PsychologicalSession {
  final String id;
  final String patientId;
  final String doctorId;
  final DateTime sessionDate;
  final int durationMinutes;
  final Map<String, int> keywordFrequency;
  final Map<String, double> emotionalTones; // fear, sadness, anger, joy
  final double overallStressLevel; // 0-10
  final String sessionNotes;
  final List<String> detectedPatterns;

  PsychologicalSession({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.sessionDate,
    required this.durationMinutes,
    required this.keywordFrequency,
    required this.emotionalTones,
    required this.overallStressLevel,
    required this.sessionNotes,
    required this.detectedPatterns,
  });

  factory PsychologicalSession.fromJson(Map<String, dynamic> json) {
    return PsychologicalSession(
      id: json['id'],
      patientId: json['patientId'],
      doctorId: json['doctorId'],
      sessionDate: DateTime.parse(json['sessionDate']),
      durationMinutes: json['durationMinutes'],
      keywordFrequency: Map<String, int>.from(json['keywordFrequency'] ?? {}),
      emotionalTones: Map<String, double>.from(json['emotionalTones'] ?? {}),
      overallStressLevel: json['overallStressLevel']?.toDouble() ?? 0.0,
      sessionNotes: json['sessionNotes'] ?? '',
      detectedPatterns: List<String>.from(json['detectedPatterns'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'doctorId': doctorId,
      'sessionDate': sessionDate.toIso8601String(),
      'durationMinutes': durationMinutes,
      'keywordFrequency': keywordFrequency,
      'emotionalTones': emotionalTones,
      'overallStressLevel': overallStressLevel,
      'sessionNotes': sessionNotes,
      'detectedPatterns': detectedPatterns,
    };
  }
}

// ============================================================================
// SURGICAL SUPPORT MODULE
// ============================================================================

class SurgicalProcedure {
  final String id;
  final String patientId;
  final String surgeonId;
  final String procedureName;
  final DateTime scheduledDate;
  final PreOpChecklist checklist;
  final String procedureNotes;
  final bool completed;

  SurgicalProcedure({
    required this.id,
    required this.patientId,
    required this.surgeonId,
    required this.procedureName,
    required this.scheduledDate,
    required this.checklist,
    required this.procedureNotes,
    this.completed = false,
  });

  factory SurgicalProcedure.fromJson(Map<String, dynamic> json) {
    return SurgicalProcedure(
      id: json['id'],
      patientId: json['patientId'],
      surgeonId: json['surgeonId'],
      procedureName: json['procedureName'],
      scheduledDate: DateTime.parse(json['scheduledDate']),
      checklist: PreOpChecklist.fromJson(json['checklist']),
      procedureNotes: json['procedureNotes'] ?? '',
      completed: json['completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'surgeonId': surgeonId,
      'procedureName': procedureName,
      'scheduledDate': scheduledDate.toIso8601String(),
      'checklist': checklist.toJson(),
      'procedureNotes': procedureNotes,
      'completed': completed,
    };
  }
}

class PreOpChecklist {
  bool patientIdentityConfirmed;
  bool allergiesReviewed;
  bool consentSigned;
  bool fastingConfirmed;
  bool medicationsReviewed;
  bool equipmentReady;
  String additionalNotes;

  PreOpChecklist({
    this.patientIdentityConfirmed = false,
    this.allergiesReviewed = false,
    this.consentSigned = false,
    this.fastingConfirmed = false,
    this.medicationsReviewed = false,
    this.equipmentReady = false,
    this.additionalNotes = '',
  });

  factory PreOpChecklist.fromJson(Map<String, dynamic> json) {
    return PreOpChecklist(
      patientIdentityConfirmed: json['patientIdentityConfirmed'] ?? false,
      allergiesReviewed: json['allergiesReviewed'] ?? false,
      consentSigned: json['consentSigned'] ?? false,
      fastingConfirmed: json['fastingConfirmed'] ?? false,
      medicationsReviewed: json['medicationsReviewed'] ?? false,
      equipmentReady: json['equipmentReady'] ?? false,
      additionalNotes: json['additionalNotes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patientIdentityConfirmed': patientIdentityConfirmed,
      'allergiesReviewed': allergiesReviewed,
      'consentSigned': consentSigned,
      'fastingConfirmed': fastingConfirmed,
      'medicationsReviewed': medicationsReviewed,
      'equipmentReady': equipmentReady,
      'additionalNotes': additionalNotes,
    };
  }

  bool get isComplete {
    return patientIdentityConfirmed &&
        allergiesReviewed &&
        consentSigned &&
        fastingConfirmed &&
        medicationsReviewed &&
        equipmentReady;
  }

  int get completedItems {
    int count = 0;
    if (patientIdentityConfirmed) count++;
    if (allergiesReviewed) count++;
    if (consentSigned) count++;
    if (fastingConfirmed) count++;
    if (medicationsReviewed) count++;
    if (equipmentReady) count++;
    return count;
  }
}

// Required imports for icons/colors

