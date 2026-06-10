import '../models/appointment.dart';

abstract class AppointmentRepository {
  List<Appointment> getAppointments();
  void addAppointment(Appointment appointment);
  void updateAppointmentStatus(String id, AppointmentStatus status);
  void updateClinicalComments(String id, String comments);
}
