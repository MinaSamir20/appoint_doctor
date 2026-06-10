enum UserRoleType { receptionist, doctor }

class UserSession {
  final UserRoleType role;
  final String? doctorName; // Set if role is doctor

  UserSession({required this.role, this.doctorName});

  bool get isReceptionist => role == UserRoleType.receptionist;
  bool get isDoctor => role == UserRoleType.doctor;

  @override
  String toString() {
    if (isDoctor) {
      return 'Doctor ($doctorName)';
    }
    return 'Receptionist';
  }
}
