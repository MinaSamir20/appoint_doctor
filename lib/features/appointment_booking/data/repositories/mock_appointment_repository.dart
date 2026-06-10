import '../../domain/models/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';

class MockAppointmentRepository implements AppointmentRepository {
  final List<Appointment> _appointments = [];

  MockAppointmentRepository() {
    _seedData();
  }

  void _seedData() {
    _appointments.addAll([
      Appointment(
        id: '1',
        patientName: 'John Doe',
        doctorName: 'Dr. Alexander Smith',
        timeSlot: '09:00 AM',
        status: AppointmentStatus.attended,
        clinicalComments: 'Patient reports mild headaches. Prescribed Rest & Hydration. Follow-up in 2 weeks.',
      ),
      Appointment(
        id: '2',
        patientName: 'Sarah Connor',
        doctorName: 'Dr. Gregory House',
        timeSlot: '10:00 AM',
        status: AppointmentStatus.noShow,
      ),
      Appointment(
        id: '3',
        patientName: 'Peter Parker',
        doctorName: 'Dr. Alexander Smith',
        timeSlot: '11:00 AM',
        status: AppointmentStatus.pending,
      ),
      Appointment(
        id: '4',
        patientName: 'Bruce Wayne',
        doctorName: 'Dr. Meredith Grey',
        timeSlot: '12:30 PM',
        status: AppointmentStatus.attended,
        clinicalComments: 'Routine athletic checkup. All vitals normal.',
      ),
      Appointment(
        id: '5',
        patientName: 'Diana Prince',
        doctorName: 'Dr. Gregory House',
        timeSlot: '02:00 PM',
        status: AppointmentStatus.pending,
      ),
      Appointment(
        id: '6',
        patientName: 'Tony Stark',
        doctorName: 'Dr. Meredith Grey',
        timeSlot: '03:30 PM',
        status: AppointmentStatus.pending,
      ),
    ]);
  }

  @override
  List<Appointment> getAppointments() {
    return List.unmodifiable(_appointments);
  }

  @override
  void addAppointment(Appointment appointment) {
    _appointments.add(appointment);
  }

  @override
  void updateAppointmentStatus(String id, AppointmentStatus status) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _appointments[index] = _appointments[index].copyWith(status: status);
    }
  }

  @override
  void updateClinicalComments(String id, String comments) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _appointments[index] = _appointments[index].copyWith(clinicalComments: comments);
    }
  }
}
