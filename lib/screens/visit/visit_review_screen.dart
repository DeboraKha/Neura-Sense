import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/patient.dart';
import '../../services/documentation_service.dart';
import '../../services/patient_service.dart';
import '../../utils/app_theme.dart';

class VisitReviewScreen extends StatefulWidget {
  final Visit visit;
  final Patient patient;

  const VisitReviewScreen({
    super.key,
    required this.visit,
    required this.patient,
  });

  @override
  State<VisitReviewScreen> createState() => _VisitReviewScreenState();
}

class _VisitReviewScreenState extends State<VisitReviewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _notesController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _notesController = TextEditingController(
      text: widget.visit.privateNotes.draftNotes,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _approveAndSign() async {
    final docService = Provider.of<DocumentationService>(context, listen: false);
    final patientService = Provider.of<PatientService>(context, listen: false);

    // Show confirmation
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve & Sign'),
        content: const Text(
          'You are about to approve and digitally sign this visit documentation. This action confirms you have reviewed and approve all content.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successGreen,
            ),
            child: const Text('Approve & Sign'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Update visit with edited notes
    final updatedVisit = widget.visit.copyWith(
      privateNotes: widget.visit.privateNotes.copyWith(
        draftNotes: _notesController.text,
      ),
    );

    // Approve and sign
    final signedVisit = await docService.approveAndSign(updatedVisit);

    // Save to patient
    await patientService.completeVisit(signedVisit);

    if (mounted) {
      // Return to home
      Navigator.popUntil(context, (route) => route.isFirst);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Visit approved and signed'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  Future<void> _generateTransferNote() async {
    final docService = Provider.of<DocumentationService>(context, listen: false);
    
    setState(() {});
    
    final transferNote = await docService.generateTransferNote(widget.visit);
    
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Transfer note generated'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Visit'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.lock), text: 'Private'),
            Tab(icon: Icon(Icons.people), text: 'Patient'),
            Tab(icon: Icon(Icons.send), text: 'Transfer'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPrivateNotesTab(),
          _buildPatientSummaryTab(),
          _buildTransferTab(),
        ],
      ),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildPrivateNotesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.primaryBlue.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock, color: AppTheme.primaryBlue, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '🔒 Private Notes - Only visible to you',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryBlue.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Draft notes
          const Text(
            'Clinical Notes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _notesController,
            enabled: _isEditing,
            maxLines: null,
            decoration: InputDecoration(
              hintText: 'No notes yet...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: _isEditing
                  ? Colors.white
                  : AppTheme.lightGray.withOpacity(0.3),
            ),
          ),

          if (!_isEditing) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _isEditing = true);
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit AI Draft'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Reject AI Suggestion?'),
                          content: const Text(
                            'This will clear the AI-generated content. You can start from scratch or record a new visit.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                setState(() {
                                  _notesController.clear();
                                  _isEditing = true;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.warningRed,
                              ),
                              child: const Text('Reject & Clear'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Reject Draft'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.warningRed,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 24),

          // AI Reasoning
          const Text(
            'AI Reasoning',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.lightGray.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.lightGray),
            ),
            child: Text(
              widget.visit.privateNotes.aiReasoning.isEmpty
                  ? 'No AI reasoning recorded'
                  : widget.visit.privateNotes.aiReasoning,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),

          const SizedBox(height: 24),

          // Differential Diagnosis
          const Text(
            'Differential Diagnosis',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (widget.visit.privateNotes.differentialDiagnosis.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.lightGray.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('No differential diagnosis'),
            )
          else
            ...widget.visit.privateNotes.differentialDiagnosis
                .asMap()
                .entries
                .map((entry) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.lightGray),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildPatientSummaryTab() {
    final summary = widget.visit.patientSummary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.successGreen.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.successGreen.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.people, color: AppTheme.successGreen, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '🤝 Patient-Safe - Can be shared with patient',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.successGreen.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Diagnosis
          _buildSummarySection(
            'Diagnosis',
            summary.diagnosisSimplified.isEmpty
                ? 'Not provided'
                : summary.diagnosisSimplified,
          ),

          // Treatment Plan
          _buildSummarySection(
            'Treatment Plan',
            summary.treatmentPlan.isEmpty
                ? 'Not provided'
                : summary.treatmentPlan,
          ),

          // Medications
          if (summary.medications.isNotEmpty) ...[
            const Text(
              'Medications',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...summary.medications.map((med) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.lightGray),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.medication, color: AppTheme.primaryBlue, size: 20),
                    const SizedBox(width: 12),
                    Expanded(child: Text(med)),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
          ],

          // Follow-up Instructions
          _buildSummarySection(
            'Follow-up Instructions',
            summary.followUpInstructions.isEmpty
                ? 'Not provided'
                : summary.followUpInstructions,
          ),

          // Follow-up Date
          if (summary.followUpDate != null)
            _buildSummarySection(
              'Follow-up Date',
              '${summary.followUpDate!.day}/${summary.followUpDate!.month}/${summary.followUpDate!.year}',
            ),
        ],
      ),
    );
  }

  Widget _buildTransferTab() {
    final hasTransferNote = widget.visit.transferNote != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accentTeal.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.accentTeal.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.send, color: AppTheme.accentTeal, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '🏥 Transfer-of-Care - Neutral clinical summary for other providers',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.accentTeal.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          if (!hasTransferNote) ...[
            // Generate button
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.note_add_outlined,
                    size: 64,
                    color: AppTheme.neutralGray.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No transfer note yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.neutralGray,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Generate a neutral clinical summary\nfor transfer of care',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.neutralGray,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _generateTransferNote,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Generate Transfer Note'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentTeal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Approval status
            if (!widget.visit.transferApproved)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.processingYellow.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.processingYellow.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.pending_actions,
                      color: AppTheme.processingYellow,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Pending Approval - Review before sharing',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.processingYellow,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Transfer note content
            const Text(
              'Clinical Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.lightGray.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.lightGray),
              ),
              child: Text(
                widget.visit.transferNote!.medicalSummary,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),

            const SizedBox(height: 16),

            // Active Problems
            if (widget.visit.transferNote!.activeProblems.isNotEmpty) ...[
              const Text(
                'Active Problems',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...widget.visit.transferNote!.activeProblems.map((problem) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.lightGray),
                  ),
                  child: Text(problem),
                );
              }),
              const SizedBox(height: 16),
            ],

            // Current Medications
            if (widget.visit.transferNote!.currentMedications.isNotEmpty) ...[
              const Text(
                'Current Medications',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...widget.visit.transferNote!.currentMedications.map((med) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.lightGray),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.medication, color: AppTheme.primaryBlue, size: 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text(med)),
                    ],
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSummarySection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.lightGray.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.lightGray),
          ),
          child: Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Doctor autonomy message
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.primaryBlue.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: AppTheme.primaryBlue.withOpacity(0.7),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '✨ AI suggests, you decide • You have full control',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.primaryBlue.withOpacity(0.8),
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (_isEditing) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _isEditing = false;
                          _notesController.text = widget.visit.privateNotes.draftNotes;
                        });
                      },
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isEditing = false;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✓ Changes saved • Ready to approve'),
                            backgroundColor: AppTheme.successGreen,
                          ),
                        );
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _approveAndSign,
                      icon: const Icon(Icons.how_to_reg),
                      label: const Text('Approve & Sign'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}