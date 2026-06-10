import 'package:flutter/material.dart';
import '../../domain/models/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentRepository _repository;
  List<Appointment> _appointments = [];

  AppointmentProvider(this._repository) {
    _loadAppointments();
  }

  List<Appointment> get appointments => _appointments;

  void _loadAppointments() {
    _appointments = List.from(_repository.getAppointments());
  }

  void addAppointment(String patientName, String doctorName, String timeSlot) {
    final newAppointment = Appointment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientName: patientName,
      doctorName: doctorName,
      timeSlot: timeSlot,
      status: AppointmentStatus.pending,
    );
    _repository.addAppointment(newAppointment);
    _loadAppointments();
    notifyListeners();
  }

  void updateStatus(String id, AppointmentStatus status) {
    _repository.updateAppointmentStatus(id, status);
    _loadAppointments();
    notifyListeners();
  }

  void updateComments(String id, String comments) {
    _repository.updateClinicalComments(id, comments);
    _loadAppointments();
    notifyListeners();
  }

  // Helper getters to filter list
  List<Appointment> getAppointmentsForDoctor(String doctorName) {
    return _appointments.where((a) => a.doctorName == doctorName).toList();
  }

  List<Appointment> getTodayAgenda(String doctorName) {
    final list = getAppointmentsForDoctor(doctorName);
    // In a real app we would sort by actual DateTime, here we can do a simple slot sort
    return list;
  }
}
