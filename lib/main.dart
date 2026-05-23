import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'services/auth_service.dart';
import 'services/patient_service.dart';
import 'services/voice_service.dart';
import 'services/documentation_service.dart';
import 'services/alerts_service.dart';
import 'services/ai_chat_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/role_based_home.dart';
import 'screens/splash/splash_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  
  // Register Hive adapters (would be generated)
  // Hive.registerAdapter(PatientAdapter());
  // Hive.registerAdapter(VisitAdapter());
  
  runApp(const ClinicalScribeApp());
}

class ClinicalScribeApp extends StatelessWidget {
  const ClinicalScribeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => PatientService()),
        ChangeNotifierProvider(create: (_) => VoiceService()),
        ChangeNotifierProvider(create: (_) => DocumentationService()),
        ChangeNotifierProvider(create: (_) => AlertsService()),
        ChangeNotifierProvider(create: (_) => AIChatService()),
      ],
      child: MaterialApp(
        title: 'Clinical Scribe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home:  SplashScreen(nextScreen: AuthWrapper()),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    
    return authService.isAuthenticated 
      ? const RoleBasedHome() 
      : const LoginScreen();
  }
}