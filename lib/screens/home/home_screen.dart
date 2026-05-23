import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/patient_service.dart';
import '../../services/documentation_service.dart';
import '../../utils/app_theme.dart';
import '../patients/patient_list_screen.dart' hide AddPatientDialog;
import '../visit/active_visit_screen.dart';
import '../settings/settings_screen.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import '../patients/patient_details_screen.dart';
import '../../alerts/alerts_screen.dart';
import '../search/search_screen.dart';
import '../ai_chat/ai_chat_screen.dart';
import '../smart_glasses/glasses_hud_screen.dart';
import '../patients/add_patient_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final List<Widget> _screens = [
    const DashboardTab(),
    const PatientListScreen(),
    const AlertsScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
                _fadeController.reset();
                _fadeController.forward();
              });
            },
            selectedItemColor: AppTheme.primaryBlue,
            unselectedItemColor: AppTheme.neutralGray,
            elevation: 0,
            backgroundColor: Colors.transparent,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                activeIcon: Icon(Icons.people),
                label: 'Patients',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications_outlined),
                activeIcon: Icon(Icons.notifications),
                label: 'Alerts',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _fabPulseController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fabPulseAnimation;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fabPulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _fabPulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _fabPulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _fabPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final patientService = Provider.of<PatientService>(context);
    final docService = Provider.of<DocumentationService>(context);

    final doctor = authService.currentDoctor;
    final allVisits = patientService.patients.expand((p) => p.visits).toList();
    final stats = docService.getStatistics(allVisits);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.primaryBlue.withAlpha(5),
                  Colors.white,
                ],
              ),
            ),
          ),

          Positioned(
            bottom: -50,
            right: -50,
            child: Opacity(
              opacity: 0.03,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Image.asset(
                  'assets/images/dna.png',
                  width: 250,
                  height: 250,
                  errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _buildEnhancedHeader(context, doctor),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 24),

                      // Quick Actions
                      _buildSectionTitle(context, 'Quick Actions', Icons.flash_on),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _EnhancedQuickActionCard(
                              icon: Icons.add_circle_outline,
                              label: 'New Visit',
                              color: AppTheme.primaryBlue,
                              gradient: const LinearGradient(
                                colors: [AppTheme.primaryBlue, AppTheme.secondaryBlue],
                              ),
                              onTap: () {
                                setState(() => _isRecording = true);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ActiveVisitScreen()),
                                ).then((_) => setState(() => _isRecording = false));
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _EnhancedQuickActionCard(
                              icon: Icons.person_add_outlined,
                              label: 'New Patient',
                              color: AppTheme.secondaryBlue,
                              gradient: const LinearGradient(
                                colors: [AppTheme.secondaryBlue, AppTheme.accentTeal],
                              ),
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => const AddPatientDialog(),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Your Impact
                      _buildSectionTitle(context, 'Your Impact', Icons.trending_up),
                      const SizedBox(height: 16),

                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: _EnhancedStatisticsCard(
                          totalVisits: stats['totalVisits'] ?? 0,
                          totalTimeSaved: stats['totalTimeSaved'] ?? 0,
                          averageTimeSaved: stats['averageTimeSaved'] ?? 0,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // AI Tools
                      _buildSectionTitle(context, 'AI Tools', Icons.psychology),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _buildAIToolCard(
                              context,
                              icon: Icons.chat_bubble_outline,
                              title: 'AI Assistant',
                              description: 'Ask clinical questions',
                              color: AppTheme.secondaryBlue,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const AIChatScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildAIToolCard(
                              context,
                              icon: Icons.smart_display_outlined,
                              title: 'Smart Glasses',
                              description: 'HUD Demo',
                              color: AppTheme.accentTeal,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SmartGlassesHUDScreen()),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Recent Patients
                      _buildSectionTitle(context, 'Recent Patients', Icons.people),
                      const SizedBox(height: 16),

                      if (patientService.patients.isEmpty)
                        const _EmptyState(
                          icon: Icons.people_outline,
                          message: 'No patients yet. Add your first patient to get started.',
                        ),

                      if (patientService.patients.isNotEmpty)
                        ...patientService.patients.take(5).map((patient) {
                          final alerts = patientService.getPatientAlerts(patient.id);
                          return _EnhancedPatientCard(
                            patientName: patient.fullName,
                            patientAge: patient.age,
                            lastVisit: patient.visits.isNotEmpty ? patient.visits.last.visitDate : null,
                            visitCount: patient.visits.length,
                            alerts: alerts,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PatientDetailsScreen(patient: patient),
                                ),
                              );
                            },
                          );
                        }),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildSmartFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildEnhancedHeader(BuildContext context, Doctor? doctor) {
    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, MMMM d').format(now);

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryBlue.withAlpha(20),
            AppTheme.secondaryBlue.withAlpha(13),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.primaryBlue.withAlpha(3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.search, color: AppTheme.primaryBlue),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  );
                },
              ),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryBlue, AppTheme.secondaryBlue],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withAlpha(8),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    doctor?.firstName[0].toUpperCase() ?? 'D',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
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
                      'Welcome back,',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.neutralGray,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor?.fullName ?? 'Doctor',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                            letterSpacing: -0.5,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: AppTheme.neutralGray,
                ),
                const SizedBox(width: 8),
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.neutralGray,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.neutralGray.withAlpha(128),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  doctor?.specialty ?? 'Internal Medicine',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.neutralGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.primaryBlue, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
              ),
        ),
      ],
    );
  }

  Widget _buildSmartFAB(BuildContext context) {
    return ScaleTransition(
      scale: _fabPulseAnimation,
      child: FloatingActionButton.extended(
        onPressed: () {
          setState(() => _isRecording = !_isRecording);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ActiveVisitScreen()),
          ).then((_) => setState(() => _isRecording = false));
        },
        backgroundColor: _isRecording ? AppTheme.warningRed : AppTheme.primaryBlue,
        elevation: 8,
        icon: Icon(_isRecording ? Icons.stop : Icons.mic),
        label: Text(
          _isRecording ? 'End Visit' : 'Start Visit',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildAIToolCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.neutralGray,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Quick Action Card
class _EnhancedQuickActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Gradient gradient;
  final VoidCallback onTap;

  const _EnhancedQuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_EnhancedQuickActionCard> createState() => _EnhancedQuickActionCardState();
}

class _EnhancedQuickActionCardState extends State<_EnhancedQuickActionCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        _controller.forward();
        setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        _controller.reverse();
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () {
        _controller.reverse();
        setState(() => _isPressed = false);
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          height: 140,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.color.withAlpha(_isPressed ? 51 : 77),
                blurRadius: _isPressed ? 10 : 20,
                offset: Offset(0, _isPressed ? 4 : 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 48, color: Colors.white),
              const SizedBox(height: 16),
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Enhanced Statistics Card
class _EnhancedStatisticsCard extends StatelessWidget {
  final int totalVisits;
  final int totalTimeSaved;
  final int averageTimeSaved;

  const _EnhancedStatisticsCard({
    required this.totalVisits,
    required this.totalTimeSaved,
    required this.averageTimeSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.successGreen.withAlpha(51),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.successGreen.withAlpha(51),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryBlue, AppTheme.primaryBlue.withAlpha(180)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.trending_up, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time Saved',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      'This Month',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.neutralGray,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'Visits',
                value: totalVisits.toString(),
                icon: Icons.medical_services,
              ),
              Container(width: 1, height: 40, color: AppTheme.lightGray),
              _StatItem(
                label: 'Saved',
                value: '${totalTimeSaved}m',
                icon: Icons.timer,
                highlighted: true,
              ),
              Container(width: 1, height: 40, color: AppTheme.lightGray),
              _StatItem(
                label: 'Average',
                value: '${averageTimeSaved}m',
                icon: Icons.speed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlighted;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: highlighted ? AppTheme.successGreen.withAlpha(51) : AppTheme.primaryBlue.withAlpha(26),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: highlighted ? AppTheme.successGreen : AppTheme.primaryBlue,
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: highlighted ? AppTheme.successGreen : AppTheme.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.neutralGray,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

// Enhanced Patient Card
class _EnhancedPatientCard extends StatelessWidget {
  final String patientName;
  final int patientAge;
  final DateTime? lastVisit;
  final int visitCount;
  final List<String> alerts;
  final VoidCallback onTap;

  const _EnhancedPatientCard({
    required this.patientName,
    required this.patientAge,
    this.lastVisit,
    required this.visitCount,
    required this.alerts,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayAlerts = alerts.take(2).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: displayAlerts.isNotEmpty ? AppTheme.warningRed.withAlpha(51) : AppTheme.lightGray,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: 'patient_$patientName',
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryBlue, AppTheme.secondaryBlue],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            patientName[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patientName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                'Age $patientAge',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.neutralGray,
                                    ),
                              ),
                              if (visitCount > 0) ...[
                                Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 8),
                                  width: 3,
                                  height: 3,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.neutralGray,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Text(
                                  '$visitCount ${visitCount == 1 ? 'visit' : 'visits'}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.neutralGray,
                                      ),
                                ),
                              ],
                              if (lastVisit != null) ...[
                                Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 8),
                                  width: 3,
                                  height: 3,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.neutralGray,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Text(
                                  _formatDate(lastVisit!),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.neutralGray,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppTheme.neutralGray),
                  ],
                ),
                if (displayAlerts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...displayAlerts.map(
                    (alert) => Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.warningRed.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 14,
                            color: AppTheme.warningRed,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              alert,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.warningRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    if (difference.inDays < 30) return '${difference.inDays ~/ 7}w ago';
    return DateFormat('MMM d').format(date);
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.neutralGray.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 56,
                color: AppTheme.neutralGray.withAlpha(128),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.neutralGray,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
