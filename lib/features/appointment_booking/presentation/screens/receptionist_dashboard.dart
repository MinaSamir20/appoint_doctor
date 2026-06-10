import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appoint_doctor/core/theme/app_theme.dart';
import 'package:appoint_doctor/features/auth/presentation/providers/auth_provider.dart';
import 'package:appoint_doctor/features/shared_widgets/status_indicator_badge.dart';
import 'package:appoint_doctor/features/shared_widgets/responsive_data_grid.dart';
import 'package:appoint_doctor/features/appointment_booking/presentation/providers/appointment_provider.dart';
import 'package:appoint_doctor/features/appointment_booking/domain/models/appointment.dart';

class ReceptionistDashboard extends StatefulWidget {
  const ReceptionistDashboard({super.key});

  @override
  State<ReceptionistDashboard> createState() => _ReceptionistDashboardState();
}

class _ReceptionistDashboardState extends State<ReceptionistDashboard> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  
  final List<String> _doctors = ['Dr. Alexander Smith', 'Dr. Gregory House', 'Dr. Meredith Grey'];
  String? _selectedDoctor;

  final List<String> _timeSlots = [
    '09:00 AM',
    '09:30 AM',
    '10:00 AM',
    '10:30 AM',
    '11:00 AM',
    '11:30 AM',
    '12:00 PM',
    '12:30 PM',
    '01:00 PM',
    '01:30 PM',
    '02:00 PM',
    '02:30 PM',
    '03:00 PM',
    '03:30 PM',
    '04:00 PM',
    '04:30 PM',
  ];
  String? _selectedTimeSlot;

  @override
  void initState() {
    super.initState();
    _selectedDoctor = _doctors.first;
    _selectedTimeSlot = _timeSlots.first;
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AppointmentProvider>(context, listen: false);
      provider.addAppointment(
        _patientNameController.text.trim(),
        _selectedDoctor!,
        _selectedTimeSlot!,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Appointment booked for ${_patientNameController.text}!'),
          backgroundColor: AppTheme.primaryTeal,
        ),
      );
      
      _patientNameController.clear();
      setState(() {
        _selectedTimeSlot = _timeSlots.first;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final appProvider = Provider.of<AppointmentProvider>(context);
    final appointments = appProvider.appointments;
    final size = MediaQuery.of(context).size;
    final isTabletOrDesktop = size.width >= 750;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.assignment_ind_rounded, color: AppTheme.primaryTeal),
            const SizedBox(width: 10),
            const Text('Receptionist Desk'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 8,
                      backgroundColor: AppTheme.primaryTeal,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Live Connected',
                      style: TextStyle(
                        color: AppTheme.primaryTeal,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.statusNoShow),
            tooltip: 'Logout',
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (isTabletOrDesktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column: Booking Form (Fixed width for layout stability on tablet/desktop)
                SizedBox(
                  width: 360,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: _buildBookingCard(),
                  ),
                ),
                // Vertical divider
                Container(
                  width: 1,
                  color: AppTheme.borderGray,
                  height: double.infinity,
                ),
                // Right Column: Live Status Board
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _buildStatusBoard(appointments, appProvider),
                  ),
                ),
              ],
            );
          } else {
            // Mobile stacked layout
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildBookingCard(),
                  const SizedBox(height: 24),
                  _buildStatusBoard(appointments, appProvider),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildBookingCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.add_circle_outline, color: AppTheme.primaryTeal, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Book New Appointment',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _patientNameController,
                decoration: const InputDecoration(
                  labelText: 'Patient Full Name',
                  prefixIcon: Icon(Icons.person_outline, color: AppTheme.primaryTeal),
                  hintText: 'e.g. John Doe',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter patient name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedDoctor,
                decoration: const InputDecoration(
                  labelText: 'Assign Doctor',
                  prefixIcon: Icon(Icons.medical_services_outlined, color: AppTheme.primaryTeal),
                ),
                items: _doctors.map((doctor) {
                  return DropdownMenuItem<String>(
                    value: doctor,
                    child: Text(doctor),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedDoctor = val),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedTimeSlot,
                decoration: const InputDecoration(
                  labelText: 'Preferred Time Slot',
                  prefixIcon: Icon(Icons.access_time_rounded, color: AppTheme.primaryTeal),
                ),
                items: _timeSlots.map((slot) {
                  return DropdownMenuItem<String>(
                    value: slot,
                    child: Text(slot),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedTimeSlot = val),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  child: const Text('Confirm Appointment Booking'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBoard(List<Appointment> appointments, AppointmentProvider provider) {
    final isTabletOrDesktop = MediaQuery.of(context).size.width >= 750;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Status Board',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Today\'s Total Queue: ${appointments.length} patients',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        appointments.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 64.0),
                  child: Column(
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 48, color: AppTheme.textLight),
                      SizedBox(height: 16),
                      Text(
                        'No appointments booked for today yet.',
                        style: TextStyle(color: AppTheme.textLight, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              )
            : isTabletOrDesktop
                ? Expanded(
                    child: ResponsiveDataGrid(
                      appointments: appointments,
                      onStatusChanged: (id, status) => provider.updateStatus(id, status),
                    ),
                  )
                : ResponsiveDataGrid(
                    appointments: appointments,
                    onStatusChanged: (id, status) => provider.updateStatus(id, status),
                  ),
      ],
    );
  }
}
