import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/staff/staff_shell.dart';
import '../screens/public/public_shell.dart';

/// Named route constants and route generator for the app.
class AppRoutes {
  AppRoutes._();

  // ── Public Routes ──
  static const String home = '/';
  static const String publicAnnouncements = '/announcements';
  static const String publicEvents = '/events';
  static const String publicAdvisories = '/advisories';
  static const String publicJobs = '/jobs';

  // ── Auth Routes ──
  static const String login = '/login';
  static const String register = '/register';

  // ── Staff Routes ──
  static const String staffDashboard = '/staff';
  static const String staffAnnouncements = '/staff/announcements';
  static const String staffEvents = '/staff/events';
  static const String staffAdvisories = '/staff/advisories';
  static const String staffJobs = '/staff/jobs';
  static const String staffSettings = '/staff/settings';

  // ── Admin Routes ──
  static const String staffUsers = '/staff/users';

  /// Generate routes with fade transition.
  static Route<dynamic> generateRoute(RouteSettings settings) {
    Widget page;

    switch (settings.name) {
      case home:
        page = const PublicShell(initialTab: 0);
        break;
      case publicAnnouncements:
        page = const PublicShell(initialTab: 1);
        break;
      case publicEvents:
        page = const PublicShell(initialTab: 2);
        break;
      case publicAdvisories:
        page = const PublicShell(initialTab: 3);
        break;
      case publicJobs:
        page = const PublicShell(initialTab: 4);
        break;
      case login:
        page = const LoginScreen();
        break;
      case register:
        page = const RegisterScreen();
        break;
      case staffDashboard:
        page = const StaffShell(initialIndex: 0);
        break;
      case staffAnnouncements:
        page = const StaffShell(initialIndex: 1);
        break;
      case staffEvents:
        page = const StaffShell(initialIndex: 2);
        break;
      case staffAdvisories:
        page = const StaffShell(initialIndex: 3);
        break;
      case staffJobs:
        page = const StaffShell(initialIndex: 4);
        break;
      case staffUsers:
        page = const StaffShell(initialIndex: 5);
        break;
      case staffSettings:
        page = const StaffShell(initialIndex: 6);
        break;
      default:
        page = const PublicShell(initialTab: 0);
    }

    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
