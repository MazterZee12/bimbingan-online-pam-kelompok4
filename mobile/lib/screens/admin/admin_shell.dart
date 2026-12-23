import 'package:bimbingan_online/core/widgets/app_shell.dart';
import 'package:bimbingan_online/features/notifications/notifications_screen.dart';
import 'package:bimbingan_online/screens/admin/admin_classes_page.dart';
import 'package:bimbingan_online/screens/admin/admin_dashboard_page.dart';
import 'package:bimbingan_online/screens/admin/admin_payments_page.dart';
import 'package:bimbingan_online/screens/admin/admin_users_page.dart';
import 'package:bimbingan_online/screens/shared/announcements_screen.dart';
import 'package:bimbingan_online/screens/shared/more_page.dart';
import 'package:flutter/material.dart';

/// Navigasi admin: Dashboard, Pengguna, Kelas, Pembayaran, Lainnya.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destinations: const [
        ShellDestination(label: 'Dashboard', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded, page: AdminDashboardPage()),
        ShellDestination(label: 'Pengguna', icon: Icons.people_outline_rounded, selectedIcon: Icons.people_rounded, page: AdminUsersPage()),
        ShellDestination(label: 'Kelas', icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded, page: AdminClassesPage()),
        ShellDestination(label: 'Pembayaran', icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long_rounded, page: AdminPaymentsPage()),
        ShellDestination(label: 'Lainnya', icon: Icons.grid_view_outlined, selectedIcon: Icons.grid_view_rounded, page: AdminMorePage()),
      ],
    );
  }
}

class AdminMorePage extends StatelessWidget {
  const AdminMorePage({super.key});

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return MorePage(
      title: 'Lainnya',
      items: [
        MoreItem(icon: Icons.campaign_outlined, label: 'Pengumuman', subtitle: 'Umum dan per kelas', onTap: () => _go(context, const AnnouncementsScreen())),
        MoreItem(icon: Icons.notifications_none_rounded, label: 'Notifikasi', onTap: () => _go(context, const NotificationsScreen())),
      ],
    );
  }
}
