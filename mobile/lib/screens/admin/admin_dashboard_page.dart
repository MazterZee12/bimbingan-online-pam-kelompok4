import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/avatar.dart';
import 'package:bimbingan_online/core/widgets/bar_chart_mini.dart';
import 'package:bimbingan_online/core/widgets/dashboard_header.dart';
import 'package:bimbingan_online/core/widgets/notification_bell.dart';
import 'package:bimbingan_online/core/widgets/section_header.dart';
import 'package:bimbingan_online/core/widgets/stat_tile.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/models/payment_model.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/providers/shell_tabs.dart';
import 'package:bimbingan_online/screens/admin/class_form_screen.dart';
import 'package:bimbingan_online/screens/admin/payment_detail_screen.dart';
import 'package:bimbingan_online/screens/admin/user_form_screen.dart';
import 'package:bimbingan_online/screens/shared/announcement_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<Map<String, dynamic>> _provider =
      AsyncProvider<Map<String, dynamic>>(() => _services.dashboard.get())..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  void _push(Widget page) {
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page)).then((_) => _provider.load(silent: true));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      body: AsyncView<Map<String, dynamic>>(
        provider: _provider,
        builder: (context, d) {
          final users = Json.map(d['users']);
          final stats = Json.map(d['stats_7d']);
          final payments = Json.list(d['recent_payments']).map(PaymentModel.fromJson).toList();
          final newUsers = Json.list(d['recent_users']).map(UserModel.fromJson).toList();
          final pending = Json.intOf(d['pending_payments']) ?? 0;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              DashboardHeader(
                name: user?.name ?? '',
                subtitle: '${Fmt.greeting()}, Admin',
                trailing: const NotificationBell(onDark: true),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: StatTile(icon: Icons.school_outlined, label: 'Total siswa', value: '${Json.intOf(users?['siswa']) ?? 0}', onTap: () => context.read<ShellTabs>().go(1))),
                        const SizedBox(width: 10),
                        Expanded(child: StatTile(icon: Icons.person_pin_outlined, label: 'Total tutor', value: '${Json.intOf(users?['tutor']) ?? 0}', color: AppColors.info, onTap: () => context.read<ShellTabs>().go(1))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: StatTile(icon: Icons.menu_book_outlined, label: 'Total kelas', value: '${Json.intOf(d['classes']) ?? 0}', color: AppColors.success, onTap: () => context.read<ShellTabs>().go(2))),
                        const SizedBox(width: 10),
                        Expanded(child: StatTile(icon: Icons.hourglass_empty_rounded, label: 'Menunggu verifikasi', value: '$pending', color: AppColors.warning, onTap: () => context.read<ShellTabs>().go(3))),
                      ],
                    ),
                  ],
                ),
              ),
              const Padding(padding: EdgeInsets.fromLTRB(16, 24, 16, 8), child: SectionHeader(title: 'Aktivitas 7 hari terakhir')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppCard(
                  child: BarChartMini(
                    values: [
                      (Json.intOf(stats?['new_users']) ?? 0).toDouble(),
                      (Json.intOf(stats?['new_enrollments']) ?? 0).toDouble(),
                      (Json.intOf(stats?['submissions']) ?? 0).toDouble(),
                    ],
                    labels: const ['Pengguna baru', 'Pendaftaran', 'Pengumpulan'],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: SectionHeader(title: 'Aksi cepat'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: _Action(icon: Icons.person_add_alt_1_outlined, label: 'Tambah pengguna', onTap: () => _push(const UserFormScreen()))),
                    const SizedBox(width: 10),
                    Expanded(child: _Action(icon: Icons.add_circle_outline_rounded, label: 'Tambah kelas', onTap: () => _push(const ClassFormScreen()))),
                    const SizedBox(width: 10),
                    Expanded(child: _Action(icon: Icons.campaign_outlined, label: 'Pengumuman', onTap: () => _push(const AnnouncementFormScreen()))),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: SectionHeader(title: 'Pembayaran terbaru', actionLabel: 'Semua', onAction: () => context.read<ShellTabs>().go(3)),
              ),
              if (payments.isEmpty)
                const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: AppCard(child: Text('Belum ada pembayaran masuk.', style: AppText.bodyMuted)))
              else
                for (final p in payments)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: AppCard(
                      onTap: () => _push(PaymentDetailScreen(paymentId: p.id)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.studentName ?? 'Siswa', style: AppText.label.copyWith(fontSize: 14)),
                                Text('${p.className ?? 'Kelas'} • ${Fmt.relative(p.createdAt)}', style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(Fmt.rupiah(p.amount), style: AppText.label.copyWith(fontSize: 13)),
                              const SizedBox(height: 4),
                              StatusBadge(Status.payment(p.status)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: SectionHeader(title: 'Pengguna baru', actionLabel: 'Semua', onAction: () => context.read<ShellTabs>().go(1)),
              ),
              for (final u in newUsers)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Avatar(name: u.name, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(u.name, style: AppText.label.copyWith(fontSize: 14)),
                            Text(u.email, style: AppText.caption),
                          ],
                        ),
                      ),
                      StatusBadge.text(Status.roleLabel(u.role), Tone.indigo),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        children: [
          Icon(icon, color: AppColors.indigo, size: 24),
          const SizedBox(height: 6),
          Text(label, style: AppText.caption.copyWith(color: AppColors.textPrimary, fontSize: 11), textAlign: TextAlign.center, maxLines: 2),
        ],
      ),
    );
  }
}
