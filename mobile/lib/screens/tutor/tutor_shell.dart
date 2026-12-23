import 'package:bimbingan_online/core/widgets/app_shell.dart';
import 'package:bimbingan_online/features/notifications/notifications_screen.dart';
import 'package:bimbingan_online/screens/shared/announcements_screen.dart';
import 'package:bimbingan_online/screens/shared/more_page.dart';
import 'package:bimbingan_online/screens/shared/schedule_screen.dart';
import 'package:bimbingan_online/screens/tutor/recap_class_picker_screen.dart';
import 'package:bimbingan_online/screens/tutor/tutor_assignments_page.dart';
import 'package:bimbingan_online/screens/tutor/tutor_classes_page.dart';
import 'package:bimbingan_online/screens/tutor/tutor_dashboard_page.dart';
import 'package:bimbingan_online/screens/tutor/tutor_grading_page.dart';
import 'package:flutter/material.dart';

/// Navigasi tutor: Beranda, Kelas, Tugas, Penilaian, Lainnya.
class TutorShell extends StatelessWidget {
  const TutorShell({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destinations: const [
        ShellDestination(label: 'Beranda', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, page: TutorDashboardPage()),
        ShellDestination(label: 'Kelas', icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded, page: TutorClassesPage()),
        ShellDestination(label: 'Tugas', icon: Icons.assignment_outlined, selectedIcon: Icons.assignment_rounded, page: TutorAssignmentsPage()),
        ShellDestination(label: 'Penilaian', icon: Icons.grade_outlined, selectedIcon: Icons.grade_rounded, page: TutorGradingPage()),
        ShellDestination(label: 'Lainnya', icon: Icons.grid_view_outlined, selectedIcon: Icons.grid_view_rounded, page: TutorMorePage()),
      ],
    );
  }
}

class TutorMorePage extends StatelessWidget {
  const TutorMorePage({super.key});

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return MorePage(
      title: 'Lainnya',
      items: [
        MoreItem(icon: Icons.campaign_outlined, label: 'Pengumuman', subtitle: 'Umum dan kelas Anda', onTap: () => _go(context, const AnnouncementsScreen())),
        MoreItem(icon: Icons.event_outlined, label: 'Jadwal bimbingan', subtitle: 'Kalender dan Google Meet', onTap: () => _go(context, const ScheduleScreen())),
        MoreItem(icon: Icons.assessment_outlined, label: 'Rekap nilai', subtitle: 'Nilai siswa dan ekspor PDF', onTap: () => _go(context, const RecapClassPickerScreen())),
        MoreItem(icon: Icons.notifications_none_rounded, label: 'Notifikasi', onTap: () => _go(context, const NotificationsScreen())),
      ],
    );
  }
}
