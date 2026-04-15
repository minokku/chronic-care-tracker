import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/main_shell.dart';
import 'screens/home_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/metrics_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/add_med_screen.dart';
import 'screens/edit_med_screen.dart';
import 'screens/symptoms_screen.dart';
import 'screens/report_screen.dart';
import 'screens/caregiver_screen.dart';
import 'screens/water_screen.dart';
import 'screens/disease_screen.dart';
import 'screens/steps_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final GoRouter router = GoRouter(
  navigatorKey: _rootKey, initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (c, s) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
    GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (c, s) => const SignupScreen()),
    ShellRoute(navigatorKey: _shellKey,
      builder: (c, s, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home', pageBuilder: (c, s) => const NoTransitionPage(child: HomeScreen())),
        GoRoute(path: '/dashboard', pageBuilder: (c, s) => const NoTransitionPage(child: DashboardScreen())),
        GoRoute(path: '/symptoms', pageBuilder: (c, s) => const NoTransitionPage(child: SymptomsScreen())),
        GoRoute(path: '/metrics', pageBuilder: (c, s) => const NoTransitionPage(child: MetricsScreen())),
        GoRoute(path: '/profile', pageBuilder: (c, s) => const NoTransitionPage(child: ProfileScreen())),
      ]),
    GoRoute(path: '/add-med', parentNavigatorKey: _rootKey, builder: (c, s) => const AddMedScreen()),
    GoRoute(path: '/edit-med', parentNavigatorKey: _rootKey, builder: (c, s) =>
      EditMedScreen(medicationId: s.uri.queryParameters['id'] ?? '')),
    GoRoute(path: '/report', parentNavigatorKey: _rootKey, builder: (c, s) => const ReportScreen()),
    GoRoute(path: '/caregiver', parentNavigatorKey: _rootKey, builder: (c, s) => const CaregiverScreen()),
    GoRoute(path: '/water', parentNavigatorKey: _rootKey, builder: (c, s) => const WaterScreen()),
    GoRoute(path: '/diseases', parentNavigatorKey: _rootKey, builder: (c, s) => const DiseaseScreen()),
    GoRoute(path: '/steps', parentNavigatorKey: _rootKey, builder: (c, s) => const StepsScreen()),
  ],
);
