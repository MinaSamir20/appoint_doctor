import 'package:flutter/material.dart';
import 'package:appoint_doctor/core/theme/app_theme.dart';
import 'package:appoint_doctor/features/appointment_booking/domain/models/appointment.dart';

class StatusIndicatorBadge extends StatelessWidget {
  final AppointmentStatus status;

  const StatusIndicatorBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    String label;
    IconData icon;

    switch (status) {
      case AppointmentStatus.pending:
        bg = AppTheme.statusPendingLight;
        text = AppTheme.statusPending;
        label = 'Pending';
        icon = Icons.hourglass_empty_rounded;
        break;
      case AppointmentStatus.attended:
        bg = AppTheme.statusAttendedLight;
        text = AppTheme.statusAttended;
        label = 'Attended';
        icon = Icons.check_circle_outline_rounded;
        break;
      case AppointmentStatus.noShow:
        bg = AppTheme.statusNoShowLight;
        text = AppTheme.statusNoShow;
        label = 'No-Show';
        icon = Icons.cancel_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: text),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
