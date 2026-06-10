import 'package:flutter/material.dart';
import 'package:appoint_doctor/core/theme/app_theme.dart';
import 'package:appoint_doctor/features/appointment_booking/domain/models/appointment.dart';
import 'appointment_row_card.dart';
import 'status_indicator_badge.dart';

class ResponsiveDataGrid extends StatelessWidget {
  final List<Appointment> appointments;
  final Function(String id, AppointmentStatus status) onStatusChanged;

  const ResponsiveDataGrid({
    super.key,
    required this.appointments,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 750) {
          // Mobile: List of cards
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: appointments.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final appointment = appointments[index];
              return AppointmentRowCard(
                appointment: appointment,
                onStatusChanged: (status) => onStatusChanged(appointment.id, status),
              );
            },
          );
        } else {
          // Desktop: Premium Data Grid Table
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppTheme.borderGray),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  // Table Header
                  Container(
                    color: AppTheme.bgSlate,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: const Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Text(
                            'TIME SLOT',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textLight,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'PATIENT NAME',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textLight,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'ASSIGNED DOCTOR',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textLight,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            'STATUS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textLight,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'QUICK ACTIONS',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textLight,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppTheme.borderGray),
                  
                  // Table Rows
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: appointments.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      color: AppTheme.borderGray,
                    ),
                    itemBuilder: (context, index) {
                      final appointment = appointments[index];
                      return _buildGridRow(context, appointment);
                    },
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }

  Widget _buildGridRow(BuildContext context, Appointment appointment) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: Colors.white,
      child: Row(
        children: [
          // Time Slot
          Expanded(
            flex: 1,
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: AppTheme.secondaryTeal),
                const SizedBox(width: 6),
                Text(
                  appointment.timeSlot,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
          
          // Patient Name
          Expanded(
            flex: 2,
            child: Text(
              appointment.patientName,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: AppTheme.textDark,
              ),
            ),
          ),
          
          // Doctor Name
          Expanded(
            flex: 2,
            child: Row(
              children: [
                const Icon(Icons.person_pin, size: 16, color: AppTheme.primaryTeal),
                const SizedBox(width: 6),
                Text(
                  appointment.doctorName,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
          
          // Status Badge
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusIndicatorBadge(status: appointment.status),
            ),
          ),
          
          // Actions
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildActionChip(
                  label: 'Pending',
                  activeColor: AppTheme.statusPending,
                  isActive: appointment.status == AppointmentStatus.pending,
                  onPressed: () => onStatusChanged(appointment.id, AppointmentStatus.pending),
                ),
                const SizedBox(width: 8),
                _buildActionChip(
                  label: 'Attended',
                  activeColor: AppTheme.statusAttended,
                  isActive: appointment.status == AppointmentStatus.attended,
                  onPressed: () => onStatusChanged(appointment.id, AppointmentStatus.attended),
                ),
                const SizedBox(width: 8),
                _buildActionChip(
                  label: 'No-Show',
                  activeColor: AppTheme.statusNoShow,
                  isActive: appointment.status == AppointmentStatus.noShow,
                  onPressed: () => onStatusChanged(appointment.id, AppointmentStatus.noShow),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip({
    required String label,
    required Color activeColor,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? activeColor : AppTheme.borderGray,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? Colors.white : AppTheme.textLight,
          ),
        ),
      ),
    );
  }
}
