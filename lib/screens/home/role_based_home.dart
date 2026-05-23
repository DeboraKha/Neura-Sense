import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../models/patient.dart'; // Ensure DoctorRole is defined here or in auth_service
import 'general_doctor_dashboard.dart';
import 'psychologist_dashboard.dart';
import 'surgeon_dashboard.dart';
import 'admin_dashboard.dart';

class RoleBasedHome extends StatelessWidget {
  const RoleBasedHome({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final doctor = authService.currentDoctor;

    if (doctor == null) {
      return const Scaffold(
        body: Center(
          child: Text('No user logged in'),
        ),
      );
    }

    // Route to appropriate dashboard based on role
    switch (doctor.role) {
      case DoctorRole.admin:
        return const AdminDashboard();
      case DoctorRole.generalDoctor:
        return const GeneralDoctorDashboard();
      case DoctorRole.psychologist:
        return const PsychologistDashboard();
      case DoctorRole.surgeon:
        return const SurgeonDashboard();
      default:
        // Fallback in case an unexpected role is encountered
        return const Scaffold(
          body: Center(
            child: Text('Role not recognized'),
          ),
        );
    }
  }
}
