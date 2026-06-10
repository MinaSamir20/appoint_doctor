import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appoint_doctor/core/theme/app_theme.dart';
import 'package:appoint_doctor/features/auth/presentation/providers/auth_provider.dart';
import 'package:appoint_doctor/features/shared_widgets/responsive_layout.dart';
import 'package:appoint_doctor/features/appointment_booking/presentation/providers/appointment_provider.dart';
import 'package:appoint_doctor/features/appointment_booking/domain/models/appointment.dart';
import 'package:appoint_doctor/features/doctor_agenda/presentation/widgets/agenda_timeline.dart';
import 'package:appoint_doctor/features/doctor_agenda/presentation/widgets/consultation_panel.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  Appointment? _selectedAppointment;

  void _openMobileConsultation(BuildContext context, Appointment appointment, AppointmentProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (_, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                controller: controller,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppTheme.borderGray,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: ConsultationPanel(
                        appointment: appointment,
                        onSaveComments: (comments) {
                          provider.updateComments(appointment.id, comments);
                          Navigator.pop(context);
                        },
                        onMarkAttended: () {
                          provider.updateStatus(appointment.id, AppointmentStatus.attended);
                          // Re-fetch the updated appointment to redraw the panel
                          final updated = provider.appointments.firstWhere((a) => a.id == appointment.id);
                          Navigator.pop(context);
                          _openMobileConsultation(context, updated, provider);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final appProvider = Provider.of<AppointmentProvider>(context);
    
    final doctorName = authProvider.currentSession?.doctorName ?? 'Doctor';
    final doctorAppointments = appProvider.getAppointmentsForDoctor(doctorName);
    
    // Sort doctor appointments chronologically by time slot
    doctorAppointments.sort((a, b) => a.timeSlot.compareTo(b.timeSlot));

    // Dynamic upcoming summary metric
    final pendingCount = doctorAppointments.where((a) => a.status == AppointmentStatus.pending).length;
    final attendedCount = doctorAppointments.where((a) => a.status == AppointmentStatus.attended).length;

    // Sync selected appointment if it was modified outside (e.g. by receptionist)
    if (_selectedAppointment != null) {
      final exists = doctorAppointments.any((a) => a.id == _selectedAppointment!.id);
      if (exists) {
        _selectedAppointment = doctorAppointments.firstWhere((a) => a.id == _selectedAppointment!.id);
      } else {
        _selectedAppointment = null;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.medical_services_rounded, color: AppTheme.primaryTeal),
            const SizedBox(width: 10),
            Text(doctorName),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.statusNoShow),
            tooltip: 'Logout',
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      body: ResponsiveLayout(
        breakpoint: 900,
        mobileBody: _buildMobileBody(doctorAppointments, appProvider, pendingCount, attendedCount),
        desktopBody: _buildDesktopBody(doctorAppointments, appProvider, pendingCount, attendedCount),
      ),
    );
  }

  Widget _buildOverviewRow(int pendingCount, int attendedCount) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            title: 'Waiting Patients',
            value: '$pendingCount',
            icon: Icons.hourglass_empty_rounded,
            color: AppTheme.statusPending,
            bgColor: AppTheme.statusPendingLight,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            title: 'Attended Today',
            value: '$attendedCount',
            icon: Icons.task_alt_rounded,
            color: AppTheme.statusAttended,
            bgColor: AppTheme.statusAttendedLight,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: bgColor,
            radius: 20,
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBody(
    List<Appointment> appointments,
    AppointmentProvider provider,
    int pendingCount,
    int attendedCount,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildOverviewRow(pendingCount, attendedCount),
          const SizedBox(height: 20),
          const Text(
            'Today\'s Agenda Timeline',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap on any patient card to enter clinical comments or mark attended.',
            style: TextStyle(fontSize: 12, color: AppTheme.textLight),
          ),
          const SizedBox(height: 16),
          AgendaTimeline(
            appointments: appointments,
            selectedAppointment: _selectedAppointment,
            onSelectAppointment: (appointment) {
              setState(() {
                _selectedAppointment = appointment;
              });
              _openMobileConsultation(context, appointment, provider);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopBody(
    List<Appointment> appointments,
    AppointmentProvider provider,
    int pendingCount,
    int attendedCount,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Timeline Agenda & Stats
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverviewRow(pendingCount, attendedCount),
                const SizedBox(height: 24),
                const Text(
                  'Today\'s Agenda Timeline',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                ),
                const SizedBox(height: 16),
                AgendaTimeline(
                  appointments: appointments,
                  selectedAppointment: _selectedAppointment,
                  onSelectAppointment: (appointment) {
                    setState(() {
                      _selectedAppointment = appointment;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        
        // Vertical Divider
        Container(
          width: 1,
          color: AppTheme.borderGray,
          height: double.infinity,
        ),
        
        // Right Column: Post-Visit Consultation Area
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _selectedAppointment == null
                ? Center(
                    child: Card(
                      color: AppTheme.bgSlate,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 80),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.assignment_ind_outlined,
                              size: 64,
                              color: AppTheme.textLight,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No Patient Selected',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Select a patient card from the agenda timeline on the left to write clinical comments or prescription.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppTheme.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ConsultationPanel(
                    appointment: _selectedAppointment!,
                    onSaveComments: (comments) {
                      provider.updateComments(_selectedAppointment!.id, comments);
                    },
                    onMarkAttended: () {
                      provider.updateStatus(_selectedAppointment!.id, AppointmentStatus.attended);
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
