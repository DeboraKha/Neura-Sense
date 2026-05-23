import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/alerts_service.dart';
import '../../services/patient_service.dart';
import '../../utils/app_theme.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  AlertSeverity? _filterSeverity;

  @override
  void initState() {
    super.initState();
    // Analyze all patients on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final alertsService = Provider.of<AlertsService>(context, listen: false);
      final patientService = Provider.of<PatientService>(context, listen: false);
      alertsService.analyzeAllPatients(patientService.patients);
    });
  }

  Color _getSeverityColor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return AppTheme.warningRed;
      case AlertSeverity.warning:
        return AppTheme.processingYellow;
      case AlertSeverity.info:
        return AppTheme.primaryBlue;
    }
  }

  String _getSeverityLabel(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return 'CRITICAL';
      case AlertSeverity.warning:
        return 'WARNING';
      case AlertSeverity.info:
        return 'INFO';
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertsService = Provider.of<AlertsService>(context);
    
    final alerts = _filterSeverity == null
        ? alertsService.alerts
        : alertsService.getAlertsBySeverity(_filterSeverity!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinical Alerts'),
      ),
      body: Column(
        children: [
          // Summary header
          Container(
            padding: const EdgeInsets.all(20),
            color: AppTheme.primaryBlue.withOpacity(0.05),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Critical',
                    alertsService.criticalCount,
                    AppTheme.warningRed,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Warning',
                    alertsService.warningCount,
                    AppTheme.processingYellow,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Total',
                    alertsService.totalCount,
                    AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),

          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _filterSeverity == null,
                    onSelected: (_) {
                      setState(() => _filterSeverity = null);
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Critical'),
                    selected: _filterSeverity == AlertSeverity.critical,
                    selectedColor: AppTheme.warningRed.withOpacity(0.2),
                    onSelected: (_) {
                      setState(() {
                        _filterSeverity = _filterSeverity == AlertSeverity.critical
                            ? null
                            : AlertSeverity.critical;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Warning'),
                    selected: _filterSeverity == AlertSeverity.warning,
                    selectedColor: AppTheme.processingYellow.withOpacity(0.2),
                    onSelected: (_) {
                      setState(() {
                        _filterSeverity = _filterSeverity == AlertSeverity.warning
                            ? null
                            : AlertSeverity.warning;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Info'),
                    selected: _filterSeverity == AlertSeverity.info,
                    selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
                    onSelected: (_) {
                      setState(() {
                        _filterSeverity = _filterSeverity == AlertSeverity.info
                            ? null
                            : AlertSeverity.info;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),

          // Alerts list
          Expanded(
            child: alerts.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: alerts.length,
                    itemBuilder: (context, index) {
                      final alert = alerts[index];
                      return _buildAlertCard(context, alert, alertsService);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.neutralGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    ClinicalAlert alert,
    AlertsService alertsService,
  ) {
    final color = _getSeverityColor(alert.severity);
    final severityLabel = _getSeverityLabel(alert.severity);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: alert.severity == AlertSeverity.critical ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    alert.icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              severityLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              alert.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        alert.patientName,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.neutralGray,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Dismiss Alert'),
                        content: const Text('Mark this alert as resolved?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              alertsService.dismissAlert(alert.id);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✓ Alert dismissed'),
                                  backgroundColor: AppTheme.successGreen,
                                ),
                              );
                            },
                            child: const Text('Dismiss'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          alert.actionRequired,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.successGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                size: 64,
                color: AppTheme.successGreen,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Active Alerts',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _filterSeverity == null
                  ? 'All systems are running smoothly'
                  : 'No ${_getSeverityLabel(_filterSeverity!).toLowerCase()} alerts',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.neutralGray,
              ),
            ),
          ],
        ),
      ),
    );
  }
}