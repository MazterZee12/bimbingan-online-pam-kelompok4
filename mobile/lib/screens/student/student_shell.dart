import 'package:bimbingan_online/core/widgets/app_shell.dart';
import 'package:bimbingan_online/features/notifications/notifications_screen.dart';
import 'package:bimbingan_online/features/offline_materials/offline_materials_screen.dart';
import 'package:bimbingan_online/screens/shared/announcements_screen.dart';
import 'package:bimbingan_online/screens/shared/more_page.dart';
import 'package:bimbingan_online/screens/shared/schedule_screen.dart';
import 'package:bimbingan_online/screens/student/my_enrollments_screen.dart';
import 'package:bimbingan_online/screens/student/student_assignments_page.dart';
import 'package:bimbingan_online/screens/student/student_classes_page.dart';
import 'package:bimbingan_online/screens/student/student_dashboard_page.dart';
import 'package:bimbingan_online/screens/student/student_grades_page.dart';
import 'package:flutter/material.dart';

/// Navigasi siswa: Beranda, Kelas, Tugas, Nilai, Profil.
class StudentShell extends StatelessWidget {
  const StudentShell({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destinations: const [
        ShellDestination(label: 'Beranda', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, page: StudentDashboardPage()),
        ShellDestination(label: 'Kelas', icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded, page: StudentClassesPage()),
        ShellDestination(label: 'Tugas', icon: Icons.assignment_outlined, selectedIcon: Icons.assignment_rounded, page: StudentAssignmentsPage()),
        ShellDestination(label: 'Nilai', icon: Icons.grade_outlined, selectedIcon: Icons.grade_rounded, page: StudentGradesPage()),
        ShellDestination(label: 'Profil', icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, page: StudentProfilePage()),
      ],
    );
  }
}

class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key});

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return MorePage(
      title: 'Profil',
      items: [
        MoreItem(icon: Icons.receipt_long_outlined, label: 'Pendaftaran dan pembayaran', subtitle: 'Status kelas dan bukti transfer', onTap: () => _go(context, const MyEnrollmentsScreen())),
        MoreItem(icon: Icons.offline_pin_outlined, label: 'Materi offline', subtitle: 'Materi yang tersimpan di perangkat', onTap: () => _go(context, const OfflineMaterialsScreen())),
        MoreItem(icon: Icons.campaign_outlined, label: 'Pengumuman', onTap: () => _go(context, const AnnouncementsScreen())),
        MoreItem(icon: Icons.event_outlined, label: 'Jadwal bimbingan', onTap: () => _go(context, const ScheduleScreen())),
        MoreItem(icon: Icons.notifications_none_rounded, label: 'Notifikasi', onTap: () => _go(context, const NotificationsScreen())),
      ],
    );
  }
}
