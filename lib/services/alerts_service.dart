import 'package:flutter/foundation.dart';
import '../models/patient.dart';
import 'package:flutter/material.dart';

enum AlertSeverity { critical, warning, info }

class ClinicalAlert {
  final String id;
  final String title;
  final String description;
  final AlertSeverity severity;
  final String patientId;
  final String patientName;
  final DateTime timestamp;
  final String actionRequired;
  final IconData icon;

  ClinicalAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.patientId,
    required this.patientName,
    required this.timestamp,
    required this.actionRequired,
    required this.icon,
  });
}



class AlertsService extends ChangeNotifier {
  final List<ClinicalAlert> _alerts = [];

  List<ClinicalAlert> get alerts => _alerts;
  
  int get criticalCount => _alerts.where((a) => a.severity == AlertSeverity.critical).length;
  int get warningCount => _alerts.where((a) => a.severity == AlertSeverity.warning).length;
  int get totalCount => _alerts.length;

  // Analyze patient and generate alerts
  void analyzePatient(Patient patient) {
    _removePatientAlerts(patient.id);
    
    // Check for medication conflicts
    _checkMedicationConflicts(patient);
    
    // Check for allergy interactions
    _checkAllergyInteractions(patient);
    
    // Check for missed follow-ups
    _checkMissedFollowUps(patient);
    
    // Check for duplicate medications
    _checkDuplicateMedications(patient);
    
    // Check for medication without indication
    _checkMedicationIndications(patient);
    
    notifyListeners();
  }

  void _removePatientAlerts(String patientId) {
    _alerts.removeWhere((alert) => alert.patientId == patientId);
  }

  void _checkMedicationConflicts(Patient patient) {
    final activeMeds = patient.medications.where((m) => m.isActive).toList();
    
    // Simulated conflict detection
    for (int i = 0; i < activeMeds.length; i++) {
      for (int j = i + 1; j < activeMeds.length; j++) {
        final med1 = activeMeds[i].name.toLowerCase();
        final med2 = activeMeds[j].name.toLowerCase();
        
        // Example: Check for known dangerous combinations
        if (_hasKnownInteraction(med1, med2)) {
          _alerts.add(ClinicalAlert(
            id: 'conflict_${patient.id}_$i$j',
            title: 'Drug Interaction Detected',
            description: '${activeMeds[i].name} and ${activeMeds[j].name} may interact. Risk: Moderate to High.',
            severity: AlertSeverity.critical,
            patientId: patient.id,
            patientName: patient.fullName,
            timestamp: DateTime.now(),
            actionRequired: 'Review medication list and consider alternatives',
            icon: Icons.warning_amber_rounded,
          ));
        }
      }
    }
  }

  bool _hasKnownInteraction(String med1, String med2) {
    // Simulated interaction database
    final knownInteractions = {
      'warfarin': ['aspirin', 'ibuprofen', 'naproxen'],
      'metformin': ['alcohol'],
      'lisinopril': ['potassium', 'spironolactone'],
      'digoxin': ['amiodarone', 'verapamil'],
      'simvastatin': ['clarithromycin', 'erythromycin'],
    };
    
    for (var entry in knownInteractions.entries) {
      if ((med1.contains(entry.key) && entry.value.any((m) => med2.contains(m))) ||
          (med2.contains(entry.key) && entry.value.any((m) => med1.contains(m)))) {
        return true;
      }
    }
    return false;
  }

  void _checkAllergyInteractions(Patient patient) {
    if (patient.allergies.isEmpty) return;
    
    final activeMeds = patient.medications.where((m) => m.isActive).toList();
    
    for (var med in activeMeds) {
      for (var allergy in patient.allergies) {
        // Check for potential cross-reactions
        if (_isPotentialAllergyConflict(med.name, allergy)) {
          _alerts.add(ClinicalAlert(
            id: 'allergy_${patient.id}_${med.id}',
            title: 'Allergy Warning',
            description: '${med.name} may conflict with ${allergy} allergy',
            severity: AlertSeverity.critical,
            patientId: patient.id,
            patientName: patient.fullName,
            timestamp: DateTime.now(),
            actionRequired: 'Verify medication safety and consider alternatives',
            icon: Icons.local_hospital,
          ));
        }
      }
    }
  }

  bool _isPotentialAllergyConflict(String medication, String allergy) {
    final medLower = medication.toLowerCase();
    final allergyLower = allergy.toLowerCase();
    
    // Direct match
    if (medLower.contains(allergyLower) || allergyLower.contains(medLower)) {
      return true;
    }
    
    // Cross-reactions
    final crossReactions = {
      'penicillin': ['amoxicillin', 'ampicillin', 'cephalexin'],
      'sulfa': ['sulfamethoxazole', 'trimethoprim'],
      'aspirin': ['ibuprofen', 'naproxen'],
    };
    
    for (var entry in crossReactions.entries) {
      if (allergyLower.contains(entry.key)) {
        if (entry.value.any((m) => medLower.contains(m))) {
          return true;
        }
      }
    }
    
    return false;
  }

  void _checkMissedFollowUps(Patient patient) {
    for (var visit in patient.visits) {
      final summary = visit.patientSummary;
      
      if (summary.followUpDate != null) {
        final daysSince = DateTime.now().difference(summary.followUpDate!).inDays;
        
        if (daysSince > 0 && daysSince < 90) {
          _alerts.add(ClinicalAlert(
            id: 'followup_${patient.id}_${visit.id}',
            title: 'Missed Follow-up',
            description: 'Follow-up was scheduled for ${_formatDate(summary.followUpDate!)} ($daysSince days ago)',
            severity: daysSince > 30 ? AlertSeverity.warning : AlertSeverity.info,
            patientId: patient.id,
            patientName: patient.fullName,
            timestamp: DateTime.now(),
            actionRequired: 'Contact patient to schedule follow-up appointment',
            icon: Icons.event_busy,
          ));
        }
      }
    }
  }

  void _checkDuplicateMedications(Patient patient) {
    final activeMeds = patient.medications.where((m) => m.isActive).toList();
    
    // Group by medication class/name
    final medNames = <String, List<Medication>>{};
    
    for (var med in activeMeds) {
      final baseName = _extractBaseMedicationName(med.name);
      medNames.putIfAbsent(baseName, () => []).add(med);
    }
    
    // Check for duplicates
    for (var entry in medNames.entries) {
      if (entry.value.length > 1) {
        _alerts.add(ClinicalAlert(
          id: 'duplicate_${patient.id}_${entry.key}',
          title: 'Duplicate Medication',
          description: 'Patient is on ${entry.value.length} medications containing ${entry.key}',
          severity: AlertSeverity.warning,
          patientId: patient.id,
          patientName: patient.fullName,
          timestamp: DateTime.now(),
          actionRequired: 'Review medication list and consolidate if appropriate',
          icon: Icons.content_copy,
        ));
      }
    }
  }

  String _extractBaseMedicationName(String fullName) {
    // Extract base name (remove dosage)
    return fullName.split(' ').first.toLowerCase();
  }

  void _checkMedicationIndications(Patient patient) {
    final activeMeds = patient.medications.where((m) => m.isActive).toList();
    
    // Check if patient has too many medications (polypharmacy alert)
    if (activeMeds.length >= 5) {
      _alerts.add(ClinicalAlert(
        id: 'polypharmacy_${patient.id}',
        title: 'Polypharmacy Alert',
        description: 'Patient is on ${activeMeds.length} active medications',
        severity: AlertSeverity.info,
        patientId: patient.id,
        patientName: patient.fullName,
        timestamp: DateTime.now(),
        actionRequired: 'Review medication necessity and consider deprescribing',
        icon: Icons.medication_liquid,
      ));
    }
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  // Get alerts for specific patient
  List<ClinicalAlert> getPatientAlerts(String patientId) {
    return _alerts.where((a) => a.patientId == patientId).toList();
  }

  // Dismiss alert
  void dismissAlert(String alertId) {
    _alerts.removeWhere((a) => a.id == alertId);
    notifyListeners();
  }

  // Clear all alerts
  void clearAllAlerts() {
    _alerts.clear();
    notifyListeners();
  }

  // Get alerts by severity
  List<ClinicalAlert> getAlertsBySeverity(AlertSeverity severity) {
    return _alerts.where((a) => a.severity == severity).toList();
  }

  // Analyze all patients
  void analyzeAllPatients(List<Patient> patients) {
    _alerts.clear();
    for (var patient in patients) {
      analyzePatient(patient);
    }
  }
  
}
