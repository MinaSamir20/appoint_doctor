enum AppointmentStatus { pending, attended, noShow }

class Appointment {
  final String id;
  final String patientName;
  final String doctorName;
  final String timeSlot; // e.g. "09:00 AM"
  final AppointmentStatus status;
  final String clinicalComments;

  Appointment({
    required this.id,
    required this.patientName,
    required this.doctorName,
    required this.timeSlot,
    required this.status,
    this.clinicalComments = '',
  });

  Appointment copyWith({
    String? id,
    String? patientName,
    String? doctorName,
    String? timeSlot,
    AppointmentStatus? status,
    String? clinicalComments,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      doctorName: doctorName ?? this.doctorName,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      clinicalComments: clinicalComments ?? this.clinicalComments,
    );
  }

  @override
  String toString() {
    return 'Appointment(id: $id, patient: $patientName, doctor: $doctorName, time: $timeSlot, status: $status)';
  }
}
