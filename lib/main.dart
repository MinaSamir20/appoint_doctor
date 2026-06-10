import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/appointment_booking/data/repositories/mock_appointment_repository.dart';
import 'features/appointment_booking/presentation/providers/appointment_provider.dart';
import 'features/appointment_booking/presentation/screens/receptionist_dashboard.dart';
import 'features/auth/domain/models/user_role.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/doctor_agenda/presentation/screens/doctor_dashboard.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider<AppointmentProvider>(
          create: (_) => AppointmentProvider(MockAppointmentRepository()),
        ),
      ],
      child: MaterialApp(
        title: 'Web_DoctorAppoints',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (!authProvider.isAuthenticated) {
      return const LoginScreen();
    }

    final session = authProvider.currentSession!;
    switch (session.role) {
      case UserRoleType.receptionist:
        return const ReceptionistDashboard();
      case UserRoleType.doctor:
        return const DoctorDashboard();
    }
  }
}
