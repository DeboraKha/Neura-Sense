import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/patient.dart'; // Import for DoctorRole

class Doctor {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String specialty;
  final String licenseNumber;
  final DoctorRole role; // Added role

  Doctor({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.specialty,
    required this.licenseNumber,
    required this.role, // Added role parameter
  });

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'specialty': specialty,
      'licenseNumber': licenseNumber,
      'role': role.name, // Save role as string
    };
  }

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      specialty: json['specialty'],
      licenseNumber: json['licenseNumber'],
      role: DoctorRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => DoctorRole.generalDoctor,
      ), // Parse role from string
    );
  }
}

class AuthService extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';
  static const String _doctorKey = 'doctor_data';

  bool _isAuthenticated = false;
  Doctor? _currentDoctor;
  String? _authToken;

  bool get isAuthenticated => _isAuthenticated;
  Doctor? get currentDoctor => _currentDoctor;
  String? get authToken => _authToken;

  AuthService() {
    _checkAuthStatus();
  }

  // Check if user is already authenticated
  Future<void> _checkAuthStatus() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final prefs = await SharedPreferences.getInstance();
      final doctorJson = prefs.getString(_doctorKey);

      if (token != null && doctorJson != null) {
        _authToken = token;
        _currentDoctor = Doctor.fromJson(
          Map<String, dynamic>.from(
            Uri.splitQueryString(doctorJson)
                .map((key, value) => MapEntry(key, value)),
          ),
        );
        _isAuthenticated = true;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error checking auth status: $e');
    }
  }

  // Login with email and password
  Future<bool> login({
    required String email,
    required String password,
    DoctorRole? role, // Added role parameter
  }) async {
    try {
      // TODO: Implement actual API call to your authentication server
      // This is a mock implementation for demonstration
      
      await Future.delayed(const Duration(seconds: 2)); // Simulate network delay

      // Mock validation
      if (email.contains('@') && password.length >= 6) {
        final selectedRole = role ?? DoctorRole.generalDoctor; // Default to general doctor
        
        // Mock doctor data
        _currentDoctor = Doctor(
          id: 'doc_123',
          firstName: 'John',
          lastName: 'Smith',
          email: email,
          specialty: selectedRole.displayName, // Use role's display name
          licenseNumber: 'MD123456',
          role: selectedRole, // Set the role
        );

        _authToken = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
        
        // Store credentials securely
        await _storage.write(key: _tokenKey, value: _authToken);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_doctorKey, _currentDoctor!.toJson().toString());

        _isAuthenticated = true;
        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      return false;
    }
  }

  // Register new doctor
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String specialty,
    required String licenseNumber,
    DoctorRole? role, // Added role parameter
  }) async {
    try {
      // TODO: Implement actual API call to your authentication server
      
      await Future.delayed(const Duration(seconds: 2)); // Simulate network delay

      final selectedRole = role ?? DoctorRole.generalDoctor; // Default to general doctor

      // Mock registration
      _currentDoctor = Doctor(
        id: 'doc_${DateTime.now().millisecondsSinceEpoch}',
        firstName: firstName,
        lastName: lastName,
        email: email,
        specialty: specialty,
        licenseNumber: licenseNumber,
        role: selectedRole, // Set the role
      );

      _authToken = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
      
      await _storage.write(key: _tokenKey, value: _authToken);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_doctorKey, _currentDoctor!.toJson().toString());

      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Registration error: $e');
      return false;
    }
  }

  // Biometric authentication
  Future<bool> authenticateWithBiometrics() async {
    try {
      // TODO: Implement biometric authentication
      // Using local_auth package
      return false;
    } catch (e) {
      debugPrint('Biometric auth error: $e');
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _storage.delete(key: _tokenKey);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_doctorKey);

      _isAuthenticated = false;
      _currentDoctor = null;
      _authToken = null;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  // Update doctor profile
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? specialty,
  }) async {
    if (_currentDoctor == null) return false;

    try {
      _currentDoctor = Doctor(
        id: _currentDoctor!.id,
        firstName: firstName ?? _currentDoctor!.firstName,
        lastName: lastName ?? _currentDoctor!.lastName,
        email: _currentDoctor!.email,
        specialty: specialty ?? _currentDoctor!.specialty,
        licenseNumber: _currentDoctor!.licenseNumber,
        role: _currentDoctor!.role, // Preserve the role
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_doctorKey, _currentDoctor!.toJson().toString());

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Profile update error: $e');
      return false;
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      // TODO: Implement actual API call
      await Future.delayed(const Duration(seconds: 1));
      return true;
    } catch (e) {
      debugPrint('Password change error: $e');
      return false;
    }
  }

  // Verify session is still valid
  Future<bool> verifySession() async {
    if (_authToken == null) return false;

    try {
      // TODO: Implement actual session verification with your server
      return true;
    } catch (e) {
      debugPrint('Session verification error: $e');
      return false;
    }
  }
}