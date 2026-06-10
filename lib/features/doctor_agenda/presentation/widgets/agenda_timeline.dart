import 'package:flutter/material.dart';
import 'package:appoint_doctor/core/theme/app_theme.dart';
import 'package:appoint_doctor/features/shared_widgets/status_indicator_badge.dart';
import 'package:appoint_doctor/features/appointment_booking/domain/models/appointment.dart';

class AgendaTimeline extends StatelessWidget {
  final List<Appointment> appointments;
  final Appointment? selectedAppointment;
  final ValueChanged<Appointment> onSelectAppointment;

  const AgendaTimeline({
    super.key,
    required this.appointments,
    required this.selectedAppointment,
    required this.onSelectAppointment,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_today_rounded, size: 48, color: AppTheme.textLight),
              SizedBox(height: 16),
              Text(
                'No appointments scheduled for today.',
                style: TextStyle(color: AppTheme.textLight, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    // Sort appointments: simple ascending sort or preserve order
    final sortedAppointments = List<Appointment>.from(appointments);

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sortedAppointments.length,
      itemBuilder: (context, index) {
        final appointment = sortedAppointments[index];
        final isSelected = selectedAppointment?.id == appointment.id;
        final isNoShow = appointment.status == AppointmentStatus.noShow;
        final isFirst = index == 0;
        final isLast = index == sortedAppointments.length - 1;

        // Upcoming banner indicator (if pending and first pending in queue)
        final isNextUpcoming = appointment.status == AppointmentStatus.pending &&
            !sortedAppointments
                .take(index)
                .any((a) => a.status == AppointmentStatus.pending);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline Dot & Line Column
              _buildTimelineIndicator(
                context,
                isFirst: isFirst,
                isLast: isLast,
                status: appointment.status,
                isSelected: isSelected,
              ),
              const SizedBox(width: 16),
              
              // Appointment Card
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Opacity(
                    opacity: isNoShow ? 0.45 : 1.0,
                    child: InkWell(
                      onTap: () => onSelectAppointment(appointment),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryLight.withOpacity(0.4)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryTeal
                                : AppTheme.borderGray,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primaryTeal.withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      appointment.timeSlot,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: isNoShow
                                            ? AppTheme.textLight
                                            : AppTheme.secondaryTeal,
                                      ),
                                    ),
                                    if (isNextUpcoming) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.statusPendingLight,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'UPCOMING',
                                          style: TextStyle(
                                            color: AppTheme.statusPending,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                StatusIndicatorBadge(status: appointment.status),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              appointment.patientName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isNoShow ? AppTheme.textLight : AppTheme.textDark,
                                decoration: isNoShow ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            if (appointment.clinicalComments.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgSlate,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppTheme.borderGray),
                                ),
                                child: Text(
                                  'Rx/Notes: ${appointment.clinicalComments}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: AppTheme.textDark,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineIndicator(
    BuildContext context, {
    required bool isFirst,
    required bool isLast,
    required AppointmentStatus status,
    required bool isSelected,
  }) {
    Color indicatorColor;
    switch (status) {
      case AppointmentStatus.pending:
        indicatorColor = AppTheme.statusPending;
        break;
      case AppointmentStatus.attended:
        indicatorColor = AppTheme.statusAttended;
        break;
      case AppointmentStatus.noShow:
        indicatorColor = AppTheme.statusNoShow;
        break;
    }

    return Container(
      width: 24,
      child: Column(
        children: [
          // Top Line
          Expanded(
            child: Container(
              width: 2,
              color: isFirst ? Colors.transparent : AppTheme.borderGray,
            ),
          ),
          // Circle Dot
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: indicatorColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppTheme.primaryTeal : Colors.white,
                width: isSelected ? 3 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: indicatorColor.withOpacity(0.4),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          // Bottom Line
          Expanded(
            child: Container(
              width: 2,
              color: isLast ? Colors.transparent : AppTheme.borderGray,
            ),
          ),
        ],
      ),
    );
  }
}
