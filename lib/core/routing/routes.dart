import 'package:flutter/material.dart';

import '../../screens/authentication/auth_screens.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/shell/main_shell.dart';
import '../../screens/splash/splash_screen.dart';

/// Named routes for the top-level flows. Detail screens that need arguments
/// are opened with [push].
class Routes {
  Routes._();
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const forgot = '/forgot-password';
  static const checkEmail = '/check-email';
  static const main = '/main';

  static Route<dynamic> generate(RouteSettings s) {
    final Widget page;
    switch (s.name) {
      case onboarding:
        page = const OnboardingScreen();
      case login:
        page = const LoginScreen();
      case signup:
        page = const SignUpScreen();
      case forgot:
        page = const ForgotPasswordScreen();
      case checkEmail:
        page = CheckEmailScreen(email: s.arguments as String? ?? '');
      case main:
        page = const MainShell();
      default:
        page = const SplashScreen();
    }
    return MaterialPageRoute(builder: (_) => page, settings: s);
  }
}

Future<T?> push<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));
