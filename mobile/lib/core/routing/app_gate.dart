import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/screens/admin/admin_shell.dart';
import 'package:bimbingan_online/screens/auth/login_screen.dart';
import 'package:bimbingan_online/screens/auth/splash_screen.dart';
import 'package:bimbingan_online/screens/student/student_shell.dart';
import 'package:bimbingan_online/screens/tutor/tutor_shell.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Memilih layar awal berdasarkan status login dan role. Backend tetap menjadi sumber otorisasi.
class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    switch (auth.status) {
      case AuthStatus.unknown:
        return const SplashScreen();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        if (user == null) return const SplashScreen();
        if (user.isAdmin) return const AdminShell();
        if (user.isTutor) return const TutorShell();
        return const StudentShell();
    }
  }
}
