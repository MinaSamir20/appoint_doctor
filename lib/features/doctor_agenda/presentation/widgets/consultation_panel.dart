import 'package:flutter/material.dart';
import 'package:appoint_doctor/core/theme/app_theme.dart';
import 'package:appoint_doctor/features/appointment_booking/domain/models/appointment.dart';

class ConsultationPanel extends StatefulWidget {
  final Appointment appointment;
  final ValueChanged<String> onSaveComments;
  final VoidCallback onMarkAttended;

  const ConsultationPanel({
    super.key,
    required this.appointment,
    required this.onSaveComments,
    required this.onMarkAttended,
  });

  @override
  State<ConsultationPanel> createState() => _ConsultationPanelState();
}

class _ConsultationPanelState extends State<ConsultationPanel> {
  final _commentsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _commentsController.text = widget.appointment.clinicalComments;
  }

  @override
  void didUpdateWidget(covariant ConsultationPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appointment.id != widget.appointment.id ||
        oldWidget.appointment.clinicalComments != widget.appointment.clinicalComments) {
      _commentsController.text = widget.appointment.clinicalComments;
    }
  }

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.appointment.status;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.borderGray, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.assignment_turned_in_rounded, color: AppTheme.primaryTeal, size: 28),
                const SizedBox(width: 8),
                const Text(
                  'Post-Visit Consultation',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
            const Divider(height: 32, color: AppTheme.borderGray),
            
            // Patient details snippet
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Patient Name', style: TextStyle(fontSize: 12, color: AppTheme.textLight)),
                    Text(
                      widget.appointment.patientName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Time Slot', style: TextStyle(fontSize: 12, color: AppTheme.textLight)),
                    Text(
                      widget.appointment.timeSlot,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.secondaryTeal),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            if (status == AppointmentStatus.attended) ...[
              const Text(
                'Clinical Comments / Prescription',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _commentsController,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Enter diagnosis findings, prescription meds, or checkup comments here...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    widget.onSaveComments(_commentsController.text.trim());
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Consultation notes saved successfully!'),
                        backgroundColor: AppTheme.statusAttended,
                      ),
                    );
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save Consultation Records'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryTeal,
                  ),
                ),
              ),
            ] else if (status == AppointmentStatus.pending) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.statusPendingLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.statusPending.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppTheme.statusPending, size: 32),
                    const SizedBox(height: 12),
                    const Text(
                      'Patient is currently waiting',
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.statusPending, fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Clinical comments and prescription sheets can only be filled once the patient is marked as "Attended".',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: widget.onMarkAttended,
                      icon: const Icon(Icons.check),
                      label: const Text('Mark Patient as Attended'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.statusAttended,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (status == AppointmentStatus.noShow) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.statusNoShowLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.statusNoShow.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppTheme.statusNoShow, size: 32),
                    const SizedBox(height: 12),
                    Text(
                      'Patient marked as No-Show',
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.statusNoShow, fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'The receptionist flagged this patient as a No-Show. No consultation comments are required or allowed unless their attendance status is updated.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppTheme.textDark),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
