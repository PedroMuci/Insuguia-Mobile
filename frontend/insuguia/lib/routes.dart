import 'package:flutter/material.dart';
import 'screens/intro_screen.dart';
import 'screens/home_screen.dart';
import 'screens/patient_form_screen.dart';
import 'screens/patient_list_screen.dart';
import 'screens/follow_up_screen.dart';
import 'screens/about_screen.dart';
import 'screens/login_screen.dart';
import 'screens/login_required_screen.dart';
import 'screens/register_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/insulin_calculation_screen.dart';
import 'screens/prescription_screen.dart';
import 'screens/prescription_calendar_screen.dart';

import '../widgets/login_guard.dart';

final Map<String, WidgetBuilder> appRoutes = {

  '/': (context) => const IntroScreen(),
  '/login': (context) => const LoginScreen(),
  '/register': (context) => const RegisterScreen(),
  '/home': (context) => const HomeScreen(),
  '/login-required': (context) => const LoginRequiredScreen(),

  '/profile': (context) => const LoginGuard(child: ProfileScreen()),
  '/patient-form': (context) => const LoginGuard(child: PatientFormScreen()),
  '/patient-list': (context) => const LoginGuard(child: PatientListScreen()),
  '/follow-up': (context) => const LoginGuard(child: FollowUpScreen()),
  '/about': (context) => const LoginGuard(child: AboutScreen()),
  
  '/insulin-calculation': (context) => const LoginGuard(child: InsulinCalculationScreen()),
  '/prescription': (context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return LoginGuard(
      child: PrescriptionScreen(patientId: args?['patientId']),
    );
  },
  '/prescription-calendar': (context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return LoginGuard(
      child: PrescriptionCalendarScreen(
        prescription: args?['prescription'],
        patient: args?['patient'],
      ),
    );
  },
};