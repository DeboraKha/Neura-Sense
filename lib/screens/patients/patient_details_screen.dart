import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/patient.dart';
import '../../services/patient_service.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';
import 'add_medication_screen.dart';
import '../visit/active_visit_screen.dart';
import 'export_screen.dart';
import 'manage_allergies_screen.dart';

class PatientDetailsScreen extends StatefulWidget {
  final Patient patient;

  const PatientDetailsScreen({super.key, required this.patient});

  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Rebuild to update FAB
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patientService = Provider.of<PatientService>(context);
    final alerts = patientService.getPatientAlerts(widget.patient.id);
    final activeMeds = patientService.getActiveMedications(widget.patient.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Patient Info
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            actions: [
              // Export button
              IconButton(
                icon: const Icon(Icons.ios_share, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExportScreen(patient: widget.patient),
                    ),
                  );
                },
                tooltip: 'Export',
              ),
              // Allergies button
              IconButton(
                icon: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ManageAllergiesScreen(patient: widget.patient),
                    ),
                  );
                },
                tooltip: 'Manage Allergies',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryBlue, AppTheme.secondaryBlue],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Hero(
                        tag: 'patient_${widget.patient.fullName}',
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              widget.patient.firstName[0].toUpperCase(),
                              style: const TextStyle(
                                color: AppTheme.primaryBlue,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.patient.fullName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Age ${widget.patient.age} • ${widget.patient.visits.length} visits',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Alerts
          if (alerts.isNotEmpty)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.warningRed.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.warningRed),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber, color: AppTheme.warningRed),
                        SizedBox(width: 8),
                        Text(
                          'Alerts',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.warningRed,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...alerts.map(
                      (alert) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          alert,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.warningRed,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Tab Bar
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverAppBarDelegate(
              TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryBlue,
                indicatorColor: AppTheme.primaryBlue,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Timeline'),
                  Tab(text: 'Medications'),
                ],
              ),
            ),
          ),

          // Tab Content
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildTimelineTab(),
                _buildMedicationsTab(activeMeds),
              ],
            ),
          ),
        ],
      ),

      // ✅ FIXED FAB — clean conditional navigation
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabController.index == 2) {
            // Medications tab → Add medication
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AddMedicationScreen(patient: widget.patient),
              ),
            );
          } else {
            // Overview / Timeline tabs → Start new visit
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ActiveVisitScreen(patient: widget.patient),
              ),
            );
          }
        },
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            _tabController.index == 2 ? Icons.add : Icons.mic,
            key: ValueKey(_tabController.index),
          ),
        ),
        label: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _tabController.index == 2 ? 'Add Medication' : 'New Visit',
            key: ValueKey(_tabController.index),
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard('Personal Information', [
            _buildInfoRow(
              'Date of Birth',
              DateFormat('MMMM d, yyyy').format(widget.patient.dateOfBirth),
            ),
            _buildInfoRow('Age', '${widget.patient.age} years'),
          ]),

          const SizedBox(height: 20),

          _buildInfoCard('Contact Information', [
            _buildInfoRow('Email', 'Not available'),
            _buildInfoRow('Phone', 'Not available'),
          ]),

          const SizedBox(height: 20),

          if (widget.patient.allergies.isNotEmpty)
            _buildInfoCard('Allergies', [
              ...widget.patient.allergies.map(
                (allergy) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning,
                        color: AppTheme.warningRed,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        allergy,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ]),
        ],
      ),
    );
  }

  Widget _buildTimelineTab() {
    final sortedVisits = widget.patient.visits.toList()
      ..sort((a, b) => b.visitDate.compareTo(a.visitDate));

    if (sortedVisits.isEmpty) {
      return const Center(
        child: Text('No visit history yet'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: sortedVisits.length,
      itemBuilder: (context, index) {
        final visit = sortedVisits[index];
        final isLast = index == sortedVisits.length - 1;
        return _buildTimelineItem(visit, isLast);
      },
    );
  }

  Widget _buildTimelineItem(Visit visit, bool isLast) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: visit.status == VisitStatus.signed
                    ? AppTheme.successGreen
                    : AppTheme.processingYellow,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 60,
                color: AppTheme.lightGray,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.lightGray),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DateFormat('MMM d, yyyy').format(visit.visitDate),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    _buildStatusBadge(visit.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Dr. ${visit.doctorName}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.neutralGray,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  visit.patientSummary.diagnosisSimplified.isEmpty
                      ? 'No diagnosis recorded'
                      : visit.patientSummary.diagnosisSimplified,
                  style: const TextStyle(fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    // TODO: Navigate to visit details
                  },
                  child: const Text('View Details'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMedicationsTab(List<Medication> medications) {
    if (medications.isEmpty) {
      return const Center(
        child: Text('No active medications'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: medications.length,
      itemBuilder: (context, index) {
        final med = medications[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.lightGray),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.medication, color: AppTheme.primaryBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      med.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildInfoRow('Dosage', med.dosage),
              _buildInfoRow('Frequency', med.frequency),
              _buildInfoRow('Prescribed by', med.prescribingDoctor),
              _buildInfoRow(
                'Start date',
                DateFormat('MMM d, yyyy').format(med.startDate),
              ),
              if (med.endDate != null)
                _buildInfoRow(
                  'End date',
                  DateFormat('MMM d, yyyy').format(med.endDate!),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.lightGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.neutralGray,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(VisitStatus status) {
    Color color;
    String text;

    switch (status) {
      case VisitStatus.signed:
        color = AppTheme.successGreen;
        text = 'Signed';
        break;
      case VisitStatus.completed:
        color = AppTheme.primaryBlue;
        text = 'Completed';
        break;
      case VisitStatus.draft:
        color = AppTheme.processingYellow;
        text = 'Draft';
        break;
      case VisitStatus.inProgress:
        color = AppTheme.warningRed;
        text = 'In Progress';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}