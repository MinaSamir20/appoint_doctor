import 'package:flutter/material.dart';
import '../../domain/models/user_role.dart';

class AuthProvider extends ChangeNotifier {
  UserSession? _currentSession;

  UserSession? get currentSession => _currentSession;
  bool get isAuthenticated => _currentSession != null;

  void loginAsReceptionist() {
    _currentSession = UserSession(role: UserRoleType.receptionist);
    notifyListeners();
  }

  void loginAsDoctor(String doctorName) {
    _currentSession = UserSession(
      role: UserRoleType.doctor,
      doctorName: doctorName,
    );
    notifyListeners();
  }

  void logout() {
    _currentSession = null;
    notifyListeners();
  }
}
