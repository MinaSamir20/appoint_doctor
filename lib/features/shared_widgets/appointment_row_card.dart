import 'package:flutter/material.dart';
import 'package:appoint_doctor/core/theme/app_theme.dart';
import 'package:appoint_doctor/features/appointment_booking/domain/models/appointment.dart';
import 'status_indicator_badge.dart';

class AppointmentRowCard extends StatelessWidget {
  final Appointment appointment;
  final ValueChanged<AppointmentStatus>? onStatusChanged;
  final bool showActions;

  const AppointmentRowCard({
    super.key,
    required this.appointment,
    this.onStatusChanged,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isCompact = size.width < 500;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                // Time Slot circle
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSlate,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderGray),
                  ),
                  child: Text(
                    appointment.timeSlot,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppTheme.secondaryTeal,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.patientName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.medical_services_outlined, size: 14, color: AppTheme.textLight),
                          const SizedBox(width: 4),
                          Text(
                            appointment.doctorName,
                            style: const TextStyle(fontSize: 13, color: AppTheme.textLight),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                StatusIndicatorBadge(status: appointment.status),
              ],
            ),
            if (showActions && onStatusChanged != null) ...[
              const Divider(height: 24, color: AppTheme.borderGray),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Update Status:',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  isCompact
                      ? _buildMiniStatusDropdown()
                      : Wrap(
                          spacing: 8,
                          children: [
                            _buildStatusButton(
                              label: 'Pending',
                              activeColor: AppTheme.statusPending,
                              isActive: appointment.status == AppointmentStatus.pending,
                              onPressed: () => onStatusChanged!(AppointmentStatus.pending),
                            ),
                            _buildStatusButton(
                              label: 'Attended',
                              activeColor: AppTheme.statusAttended,
                              isActive: appointment.status == AppointmentStatus.attended,
                              onPressed: () => onStatusChanged!(AppointmentStatus.attended),
                            ),
                            _buildStatusButton(
                              label: 'No-Show',
                              activeColor: AppTheme.statusNoShow,
                              isActive: appointment.status == AppointmentStatus.noShow,
                              onPressed: () => onStatusChanged!(AppointmentStatus.noShow),
                            ),
                          ],
                        ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton({
    required String label,
    required Color activeColor,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: isActive ? activeColor.withOpacity(0.12) : Colors.transparent,
        side: BorderSide(
          color: isActive ? activeColor : AppTheme.borderGray,
          width: isActive ? 1.5 : 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? activeColor : AppTheme.textLight,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildMiniStatusDropdown() {
    return DropdownButton<AppointmentStatus>(
      value: appointment.status,
      underline: Container(),
      icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryTeal),
      onChanged: (AppointmentStatus? newStatus) {
        if (newStatus != null && onStatusChanged != null) {
          onStatusChanged!(newStatus);
        }
      },
      items: const [
        DropdownMenuItem(
          value: AppointmentStatus.pending,
          child: Text('Pending', style: TextStyle(fontSize: 13, color: AppTheme.statusPending)),
        ),
        DropdownMenuItem(
          value: AppointmentStatus.attended,
          child: Text('Attended', style: TextStyle(fontSize: 13, color: AppTheme.statusAttended)),
        ),
        DropdownMenuItem(
          value: AppointmentStatus.noShow,
          child: Text('No-Show', style: TextStyle(fontSize: 13, color: AppTheme.statusNoShow)),
        ),
      ],
    );
  }
}
