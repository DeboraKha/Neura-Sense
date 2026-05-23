import 'package:flutter/foundation.dart';
import '../models/patient.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PatientService extends ChangeNotifier {
  List<Patient> _patients = [];
  Patient? _currentPatient;
  Visit? _currentVisit;
  
  List<Patient> get patients => _patients;
  Patient? get currentPatient => _currentPatient;
  Visit? get currentVisit => _currentVisit;
  
  // Initialize service and load data
  Future<void> initialize() async {
    await _loadPatients();
  }

  // Load patients from local storage
  Future<void> _loadPatients() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final patientsJson = prefs.getString('patients');
      
      if (patientsJson != null) {
        final List<dynamic> decoded = jsonDecode(patientsJson);
        _patients = decoded.map((json) => Patient.fromJson(json)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading patients: $e');
    }
  }

  // Save patients to local storage
  Future<void> _savePatients() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final patientsJson = jsonEncode(
        _patients.map((p) => p.toJson()).toList(),
      );
      await prefs.setString('patients', patientsJson);
    } catch (e) {
      debugPrint('Error saving patients: $e');
    }
  }

  // Create new patient
  Future<Patient> createPatient({
    required String firstName,
    required String lastName,
    required DateTime dateOfBirth,
    List<String>? allergies,
  }) async {
    final patient = Patient.create(
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      allergies: allergies,
    );

    _patients.add(patient);
    await _savePatients();
    notifyListeners();

    return patient;
  }

  // Update patient
  Future<void> updatePatient(Patient patient) async {
    final index = _patients.indexWhere((p) => p.id == patient.id);
    if (index != -1) {
      _patients[index] = patient;
      await _savePatients();
      notifyListeners();
    }
  }

  // Delete patient
  Future<void> deletePatient(String patientId) async {
    _patients.removeWhere((p) => p.id == patientId);
    await _savePatients();
    notifyListeners();
  }

  // Get patient by ID
  Patient? getPatientById(String patientId) {
    try {
      return _patients.firstWhere((p) => p.id == patientId);
    } catch (e) {
      return null;
    }
  }

  // Search patients by name
  List<Patient> searchPatients(String query) {
    if (query.isEmpty) return _patients;
    
    final lowerQuery = query.toLowerCase();
    return _patients.where((patient) {
      final fullName = patient.fullName.toLowerCase();
      return fullName.contains(lowerQuery);
    }).toList();
  }

  // Set current patient (for smart glasses face recognition)
  void setCurrentPatient(Patient patient) {
    _currentPatient = patient;
    notifyListeners();
  }

  // Start new visit
  Future<Visit> startVisit({
    required String patientId,
    required String doctorId,
    required String doctorName,
  }) async {
    final patient = getPatientById(patientId);
    if (patient == null) {
      throw Exception('Patient not found');
    }

    final visit = Visit.create(
      patientId: patientId,
      doctorId: doctorId,
      doctorName: doctorName,
    );

    _currentVisit = visit;
    notifyListeners();

    return visit;
  }

  // Update current visit
  void updateCurrentVisit(Visit visit) {
    _currentVisit = visit;
    notifyListeners();
  }

  // Complete visit and save to patient record
  Future<void> completeVisit(Visit visit) async {
    final patient = getPatientById(visit.patientId);
    if (patient == null) return;

    final updatedVisits = List<Visit>.from(patient.visits)..add(visit);
    final updatedPatient = patient.copyWith(visits: updatedVisits);

    await updatePatient(updatedPatient);
    _currentVisit = null;
    notifyListeners();
  }

  // Get patient's visit history
  List<Visit> getPatientVisits(String patientId) {
    final patient = getPatientById(patientId);
    return patient?.visits ?? [];
  }

  // Get patient's active medications
  List<Medication> getActiveMedications(String patientId) {
    final patient = getPatientById(patientId);
    if (patient == null) return [];
    
    return patient.medications.where((med) => med.isActive).toList();
  }

  // Add medication to patient
  Future<void> addMedication({
    required String patientId,
    required String name,
    required String dosage,
    required String frequency,
    required DateTime startDate,
    DateTime? endDate,
    String? instructions,
  }) async {
    final patient = getPatientById(patientId);
    if (patient == null) return;

    // Create medication object
    final medication = Medication(
      id: 'med_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      dosage: dosage,
      frequency: frequency,
      startDate: startDate,
      endDate: endDate,
      prescribingDoctor: 'Current Doctor', // TODO: Get from auth service
      notes: instructions,
    );

    // Check for duplicate medications
    final hasDuplicate = patient.medications.any(
      (med) => med.name.toLowerCase() == medication.name.toLowerCase() && med.isActive,
    );

    if (hasDuplicate) {
      // Alert doctor about duplicate
      debugPrint('⚠️ ALERT: Duplicate medication detected - ${medication.name}');
    }

    final updatedMedications = List<Medication>.from(patient.medications)
      ..add(medication);
    final updatedPatient = patient.copyWith(medications: updatedMedications);

    await updatePatient(updatedPatient);
  }

  // Add allergy to patient
  Future<void> addAllergy(String patientId, String allergy) async {
    final patient = getPatientById(patientId);
    if (patient == null) return;

    final updatedAllergies = List<String>.from(patient.allergies)..add(allergy);
    final updatedPatient = patient.copyWith(allergies: updatedAllergies);

    await updatePatient(updatedPatient);
  }

  // Remove allergy from patient
  Future<void> removeAllergy(String patientId, String allergy) async {
    final patient = getPatientById(patientId);
    if (patient == null) return;

    final updatedAllergies = List<String>.from(patient.allergies)..remove(allergy);
    final updatedPatient = patient.copyWith(allergies: updatedAllergies);

    await updatePatient(updatedPatient);
  }

  // Get patient alerts (allergies, duplicate meds, missed follow-ups)
  List<String> getPatientAlerts(String patientId) {
    final patient = getPatientById(patientId);
    if (patient == null) return [];

    final alerts = <String>[];

    // Allergy alerts
    if (patient.allergies.isNotEmpty) {
      alerts.add('⚠️ ALLERGIES: ${patient.allergies.join(", ")}');
    }

    // Duplicate medication check
    final activeMeds = patient.medications.where((m) => m.isActive).toList();
    final medNames = <String, int>{};
    for (final med in activeMeds) {
      final name = med.name.toLowerCase();
      medNames[name] = (medNames[name] ?? 0) + 1;
    }
    medNames.forEach((name, count) {
      if (count > 1) {
        alerts.add('⚠️ DUPLICATE MEDICATION: $name ($count prescriptions)');
      }
    });

    // Missed follow-ups
    final today = DateTime.now();
    for (final visit in patient.visits) {
      final followUpDate = visit.patientSummary.followUpDate;
      if (followUpDate != null && followUpDate.isBefore(today)) {
        final daysPast = today.difference(followUpDate).inDays;
        alerts.add('⚠️ MISSED FOLLOW-UP: $daysPast days overdue');
      }
    }

    return alerts;
  }

  // Get patient timeline (visits sorted by date)
  List<Visit> getPatientTimeline(String patientId) {
    final visits = getPatientVisits(patientId);
    visits.sort((a, b) => b.visitDate.compareTo(a.visitDate));
    return visits;
  }

  // Export patient summary for transfer of care
  Future<String> exportPatientSummary({
    required String patientId,
    required bool includePrivateNotes,
  }) async {
    final patient = getPatientById(patientId);
    if (patient == null) return '';

    final buffer = StringBuffer();
    buffer.writeln('PATIENT SUMMARY');
    buffer.writeln('=' * 50);
    buffer.writeln('Name: ${patient.fullName}');
    buffer.writeln('Age: ${patient.age}');
    buffer.writeln('DOB: ${patient.dateOfBirth.toLocal().toString().split(' ')[0]}');
    buffer.writeln();

    // Allergies
    if (patient.allergies.isNotEmpty) {
      buffer.writeln('ALLERGIES:');
      for (final allergy in patient.allergies) {
        buffer.writeln('  - $allergy');
      }
      buffer.writeln();
    }

    // Active Medications
    final activeMeds = getActiveMedications(patientId);
    if (activeMeds.isNotEmpty) {
      buffer.writeln('CURRENT MEDICATIONS:');
      for (final med in activeMeds) {
        buffer.writeln('  - ${med.name} ${med.dosage} - ${med.frequency}');
      }
      buffer.writeln();
    }

    // Recent Visits
    final recentVisits = getPatientTimeline(patientId).take(5).toList();
    if (recentVisits.isNotEmpty) {
      buffer.writeln('RECENT VISITS:');
      for (final visit in recentVisits) {
        buffer.writeln('\n${visit.visitDate.toLocal().toString().split(' ')[0]}');
        buffer.writeln('Provider: ${visit.doctorName}');
        
        if (includePrivateNotes) {
          buffer.writeln('Notes: ${visit.privateNotes.draftNotes}');
        } else {
          buffer.writeln('Diagnosis: ${visit.patientSummary.diagnosisSimplified}');
          buffer.writeln('Treatment: ${visit.patientSummary.treatmentPlan}');
        }
      }
    }

    return buffer.toString();
  }

  // Clear all data (for testing/development)
  Future<void> clearAllData() async {
    _patients.clear();
    _currentPatient = null;
    _currentVisit = null;
    await _savePatients();
    notifyListeners();
  }
}