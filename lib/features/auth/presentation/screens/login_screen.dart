import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appoint_doctor/core/theme/app_theme.dart';
import 'package:appoint_doctor/features/auth/presentation/providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final List<String> _doctors = ['Dr. Alexander Smith', 'Dr. Gregory House', 'Dr. Meredith Grey'];
  String? _selectedDoctor;

  @override
  void initState() {
    super.initState();
    _selectedDoctor = _doctors.first;
  }

  @override
  Widget build(override) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 800;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE0F2F1), // Very light teal
              Color(0xFFF1F5F9), // Slate bg
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Branding Header
                  const Icon(
                    Icons.local_hospital_rounded,
                    size: 64,
                    color: AppTheme.primaryTeal,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Web_DoctorAppoints',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppTheme.secondaryTeal,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Integrated Clinic Management System',
                    style: TextStyle(
                      color: AppTheme.textLight,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Login cards layout
                  isDesktop
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRoleCard(
                              context,
                              title: 'Receptionist Portal',
                              subtitle: 'Log appointments, manage daily queue, and update patient statuses.',
                              icon: Icons.assignment_ind_rounded,
                              onPressed: () => authProvider.loginAsReceptionist(),
                              buttonText: 'Enter Receptionist Dashboard',
                            ),
                            const SizedBox(width: 32),
                            _buildDoctorLoginCard(context, authProvider),
                          ],
                        )
                      : Column(
                          children: [
                            _buildRoleCard(
                              context,
                              title: 'Receptionist Portal',
                              subtitle: 'Log appointments, manage daily queue, and update patient statuses.',
                              icon: Icons.assignment_ind_rounded,
                              onPressed: () => authProvider.loginAsReceptionist(),
                              buttonText: 'Enter Receptionist Dashboard',
                            ),
                            const SizedBox(height: 24),
                            _buildDoctorLoginCard(context, authProvider),
                          ],
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onPressed,
    required String buttonText,
  }) {
    return Container(
      width: 380,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppTheme.borderGray, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.primaryLight,
            child: Icon(icon, size: 28, color: AppTheme.primaryTeal),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textLight,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryTeal,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(buttonText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorLoginCard(BuildContext context, AuthProvider authProvider) {
    return Container(
      width: 380,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppTheme.borderGray, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.primaryLight,
            child: Icon(Icons.medical_services_rounded, size: 28, color: AppTheme.primaryTeal),
          ),
          const SizedBox(height: 24),
          const Text(
            'Doctor Portal',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'View your schedule, track live attendance, and complete post-visit clinical notes.',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textLight,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _selectedDoctor,
            decoration: const InputDecoration(
              labelText: 'Select Doctor Profile',
              prefixIcon: Icon(Icons.person, color: AppTheme.primaryTeal),
            ),
            items: _doctors.map((doctor) {
              return DropdownMenuItem<String>(
                value: doctor,
                child: Text(
                  doctor,
                  style: const TextStyle(fontSize: 14, color: AppTheme.textDark),
                ),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedDoctor = val;
              });
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_selectedDoctor != null) {
                  authProvider.loginAsDoctor(_selectedDoctor!);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryTeal,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Enter Doctor Dashboard'),
            ),
          ),
        ],
      ),
    );
  }
}
