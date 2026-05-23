import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/voice_service.dart';
import '../../services/patient_service.dart';
import '../../services/documentation_service.dart';
import '../../services/auth_service.dart';
import '../../models/patient.dart';
import '../../utils/app_theme.dart';
import '../visit/visit_review_screen.dart';
import 'dart:async';

class ActiveVisitScreen extends StatefulWidget {
  final Patient? patient;

  const ActiveVisitScreen({super.key, this.patient});

  @override
  State<ActiveVisitScreen> createState() => _ActiveVisitScreenState();
}

class _ActiveVisitScreenState extends State<ActiveVisitScreen>
    with TickerProviderStateMixin {
  Timer? _timer;
  int _elapsedSeconds = 0;
  Visit? _currentVisit;
  bool _showCommands = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _waveAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );

    _initializeVisit();
  }

  void _initializeVisit() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final patientService = Provider.of<PatientService>(context, listen: false);

    if (widget.patient != null && authService.currentDoctor != null) {
      final visit = await patientService.startVisit(
        patientId: widget.patient!.id,
        doctorId: authService.currentDoctor!.id,
        doctorName: authService.currentDoctor!.fullName,
      );
      setState(() {
        _currentVisit = visit;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _handleStartRecording() async {
    final voiceService = Provider.of<VoiceService>(context, listen: false);
    await voiceService.startRecording();
    _startTimer();
  }

  Future<void> _handlePauseRecording() async {
    final voiceService = Provider.of<VoiceService>(context, listen: false);
    await voiceService.pauseRecording();
    _stopTimer();
    _pulseController.stop();
  }

  Future<void> _handleResumeRecording() async {
    final voiceService = Provider.of<VoiceService>(context, listen: false);
    await voiceService.resumeRecording();
    _startTimer();
    _pulseController.repeat(reverse: true);
  }

  Future<void> _handleStopRecording() async {
    final voiceService = Provider.of<VoiceService>(context, listen: false);
    final docService = Provider.of<DocumentationService>(context, listen: false);

    _stopTimer();

    final transcript = await voiceService.stopRecording();

    if (transcript != null && widget.patient != null) {
      // Show loading overlay
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildProcessingDialog(),
      );

      final visit = _currentVisit ?? Visit.create(
        patientId: widget.patient!.id,
        doctorId: 'doc_123',
        doctorName: 'Dr. John Smith',
      );

      final updatedVisit = await docService.generateDocumentation(
        visit: visit.copyWith(durationMinutes: _elapsedSeconds ~/ 60),
        transcript: transcript,
        patientContext:
            'Patient: ${widget.patient!.fullName}, Age: ${widget.patient!.age}',
      );

      if (mounted) {
        Navigator.pop(context); // Close loading
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => VisitReviewScreen(
              visit: updatedVisit,
              patient: widget.patient!,
            ),
          ),
        );
      }
    } else if (transcript == null) {
      // No patient - just go back
      if (mounted) Navigator.pop(context);
    }
  }

  Widget _buildProcessingDialog() {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              color: AppTheme.primaryBlue,
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            const Text(
              'AI Processing Visit',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Generating documentation...',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.neutralGray,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha:0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '✨ AI suggests, you decide',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.primaryBlue,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final voiceService = Provider.of<VoiceService>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.patient?.fullName ?? 'New Visit'),
        actions: [
          // Voice command toggle
          IconButton(
            icon: Icon(
              _showCommands ? Icons.record_voice_over : Icons.mic_none,
              color: _showCommands ? AppTheme.primaryBlue : null,
            ),
            onPressed: () {
              setState(() {
                _showCommands = !_showCommands;
              });
              if (_showCommands) {
                voiceService.startCommandListening();
              } else {
                voiceService.stopCommandListening();
              }
            },
            tooltip: 'Voice Commands',
          ),
        ],
      ),
      body: Column(
        children: [
          // Patient HUD (if patient selected)
          if (widget.patient != null)
            _buildPatientHUD(),

          // Main recording area
          Expanded(
            child: _buildRecordingArea(voiceService),
          ),

          // Voice commands panel
          if (_showCommands)
            _buildCommandsPanel(),

          // Control buttons
          _buildControls(voiceService),
        ],
      ),
    );
  }

  Widget _buildPatientHUD() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryBlue.withValues(alpha:0.08),
            AppTheme.secondaryBlue.withValues(alpha:0.05),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: AppTheme.lightGray),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryBlue, AppTheme.secondaryBlue],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    widget.patient!.firstName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.patient!.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Age ${widget.patient!.age}',
                      style: TextStyle(
                        color: AppTheme.neutralGray,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Allergy alert
          if (widget.patient!.allergies.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.warningRed.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.warningRed.withValues(alpha:0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppTheme.warningRed,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ALLERGIES: ${widget.patient!.allergies.join(", ")}',
                      style: const TextStyle(
                        color: AppTheme.warningRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecordingArea(VoiceService voiceService) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated recording indicator
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer pulse ring
              if (voiceService.state == RecordingState.recording)
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.recordingActive.withValues(alpha:0.1),
                    ),
                  ),
                ),

              // Middle ring
              if (voiceService.state == RecordingState.recording)
                ScaleTransition(
                  scale: Tween<double>(begin: 1.0, end: 1.1).animate(
                    CurvedAnimation(
                        parent: _pulseController, curve: Curves.easeInOut),
                  ),
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.recordingActive.withValues(alpha:0.15),
                    ),
                  ),
                ),

              // Main circle
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _getRecordingColor(voiceService.state).withValues(alpha:0.1),
                  border: Border.all(
                    color: _getRecordingColor(voiceService.state),
                    width: 3,
                  ),
                ),
                child: Icon(
                  _getRecordingIcon(voiceService.state),
                  size: 56,
                  color: _getRecordingColor(voiceService.state),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Status text
          Text(
            _getStatusText(voiceService.state),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: _getRecordingColor(voiceService.state),
            ),
          ),

          const SizedBox(height: 8),

          // Timer
          Text(
            _formatDuration(_elapsedSeconds),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: _getRecordingColor(voiceService.state),
              fontWeight: FontWeight.w300,
              fontFeatures: [const FontFeature.tabularFigures()],
            ),
          ),

          const SizedBox(height: 32),

          // Live transcript
          if (voiceService.currentTranscript.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.lightGray.withValues(alpha:0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.lightGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppTheme.recordingActive,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'LIVE TRANSCRIPT',
                        style: AppTheme.labelStyle.copyWith(
                          color: AppTheme.recordingActive,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    voiceService.currentTranscript,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            )
          else if (voiceService.state == RecordingState.idle)
            Column(
              children: [
                Icon(
                  Icons.mic_none,
                  size: 32,
                  color: AppTheme.neutralGray.withValues(alpha:0.4),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap "Start Recording" to begin',
                  style: TextStyle(
                    color: AppTheme.neutralGray.withValues(alpha:0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCommandsPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha:0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha:0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.record_voice_over,
                  size: 16, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'VOICE COMMANDS ACTIVE',
                style: AppTheme.labelStyle.copyWith(
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildCommandRow('"Start visit"', 'Begin recording'),
          _buildCommandRow('"Pause recording"', 'Pause'),
          _buildCommandRow('"Resume recording"', 'Continue'),
          _buildCommandRow('"End visit"', 'Stop and process'),
          _buildCommandRow('"Add note: [text]"', 'Quick annotation'),
        ],
      ),
    );
  }

  Widget _buildCommandRow(String command, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha:0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              command,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '→ $description',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.neutralGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(VoiceService voiceService) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // State-based controls
            if (voiceService.state == RecordingState.idle)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _handleStartRecording,
                  icon: const Icon(Icons.mic, size: 24),
                  label: const Text(
                    'Start Recording',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

            if (voiceService.state == RecordingState.recording)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: _handlePauseRecording,
                        icon: const Icon(Icons.pause),
                        label: const Text('Pause'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _handleStopRecording,
                        icon: const Icon(Icons.stop),
                        label: const Text(
                          'End Visit',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.warningRed,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            if (voiceService.state == RecordingState.paused)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _handleResumeRecording,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Resume'),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: _handleStopRecording,
                        icon: const Icon(Icons.stop),
                        label: const Text('End Visit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.warningRed,
                          side: const BorderSide(color: AppTheme.warningRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            if (voiceService.state == RecordingState.processing)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: null,
                  icon: const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  label: const Text('Processing...'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.processingYellow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getRecordingColor(RecordingState state) {
    switch (state) {
      case RecordingState.recording:
        return AppTheme.recordingActive;
      case RecordingState.paused:
        return AppTheme.processingYellow;
      case RecordingState.processing:
        return AppTheme.primaryBlue;
      default:
        return AppTheme.neutralGray;
    }
  }

  IconData _getRecordingIcon(RecordingState state) {
    switch (state) {
      case RecordingState.recording:
        return Icons.mic;
      case RecordingState.paused:
        return Icons.pause;
      case RecordingState.processing:
        return Icons.hourglass_empty;
      default:
        return Icons.mic_none;
    }
  }

  String _getStatusText(RecordingState state) {
    switch (state) {
      case RecordingState.recording:
        return 'Recording';
      case RecordingState.paused:
        return 'Paused';
      case RecordingState.processing:
        return 'Processing';
      default:
        return 'Ready';
    }
  }
}