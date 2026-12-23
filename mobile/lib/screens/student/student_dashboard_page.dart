import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/dashboard_header.dart';
import 'package:bimbingan_online/core/widgets/notification_bell.dart';
import 'package:bimbingan_online/core/widgets/section_header.dart';
import 'package:bimbingan_online/features/offline_materials/offline_materials_screen.dart';
import 'package:bimbingan_online/models/announcement_model.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/models/session_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/providers/shell_tabs.dart';
import 'package:bimbingan_online/screens/shared/announcements_screen.dart';
import 'package:bimbingan_online/screens/shared/assignment_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/class_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/schedule_screen.dart';
import 'package:bimbingan_online/screens/shared/session_detail_screen.dart';
import 'package:bimbingan_online/screens/student/my_enrollments_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class _StudentHome {
  const _StudentHome(this.dashboard, this.classes);

  final Map<String, dynamic> dashboard;
  final List<ClassModel> classes;
}

class StudentDashboardPage extends StatefulWidget {
  const StudentDashboardPage({super.key});

  @override
  State<StudentDashboardPage> createState() => _StudentDashboardPageState();
}

class _StudentDashboardPageState extends State<StudentDashboardPage> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<_StudentHome> _provider = AsyncProvider<_StudentHome>(() async {
    final dashboard = _services.dashboard.get();
    final classes = _services.classes.list(mine: true);
    return _StudentHome(await dashboard, await classes);
  })..load();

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
      body: AsyncView<_StudentHome>(
        provider: _provider,
        builder: (context, home) {
          final d = home.dashboard;
          final due = Json.list(d['due_soon']).map(AssignmentModel.fromJson).toList();
          final sessions = Json.list(d['upcoming_sessions']).map(SessionModel.fromJson).toList();
          final announcements = Json.list(d['latest_announcements']).map(AnnouncementModel.fromJson).toList();
          final activity = Json.list(d['recent_activity']);
          final grade = Json.map(d['grade_summary']);
          final average = Json.doubleOf(grade?['average_score']);

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              DashboardHeader(
                name: user?.name ?? '',
                subtitle: '${Fmt.greeting()},',
                trailing: const NotificationBell(onDark: true),
                bottom: Row(
                  children: [
                    Expanded(child: _HeaderStat(value: '${home.classes.length}', label: 'Kelas diikuti')),
                    const SizedBox(width: 10),
                    Expanded(child: _HeaderStat(value: '${due.length}', label: 'Tugas 7 hari')),
                    const SizedBox(width: 10),
                    Expanded(child: _HeaderStat(value: average == null ? 'Belum ada' : Fmt.score(average), label: 'Rata rata nilai')),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Row(
                  children: [
                    Expanded(child: _Shortcut(icon: Icons.event_outlined, label: 'Jadwal', onTap: () => _push(const ScheduleScreen()))),
                    Expanded(child: _Shortcut(icon: Icons.campaign_outlined, label: 'Pengumuman', onTap: () => _push(const AnnouncementsScreen()))),
                    Expanded(child: _Shortcut(icon: Icons.offline_pin_outlined, label: 'Offline', onTap: () => _push(const OfflineMaterialsScreen()))),
                    Expanded(child: _Shortcut(icon: Icons.receipt_long_outlined, label: 'Pembayaran', onTap: () => _push(const MyEnrollmentsScreen()))),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: SectionHeader(title: 'Kelas saya', actionLabel: 'Lihat semua', onAction: () => context.read<ShellTabs>().go(1)),
              ),
              if (home.classes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Belum mengikuti kelas', style: AppText.section),
                        const SizedBox(height: 4),
                        const Text('Pilih kelas di katalog lalu daftar untuk mulai belajar.', style: AppText.bodyMuted),
                        const SizedBox(height: 12),
                        AppButton(label: 'Jelajahi kelas', expand: false, onPressed: () => context.read<ShellTabs>().go(1)),
                      ],
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 132,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: home.classes.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final c = home.classes[i];
                      return SizedBox(
                        width: 240,
                        child: AppCard(
                          onTap: () => _push(ClassDetailScreen(classId: c.id)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${c.subject} • ${c.level}', style: AppText.caption.copyWith(color: AppColors.indigo)),
                              const SizedBox(height: 4),
                              Text(c.name, style: AppText.section.copyWith(fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const Spacer(),
                              Text(c.tutorName ?? '', style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(c.schedule ?? '', style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: SectionHeader(title: 'Sesi berikutnya', actionLabel: 'Jadwal', onAction: () => _push(const ScheduleScreen())),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: sessions.isEmpty
                    ? const AppCard(child: Text('Belum ada sesi bimbingan terjadwal.', style: AppText.bodyMuted))
                    : AppCard(
                        onTap: () => _push(SessionDetailScreen(session: sessions.first)),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.videocam_outlined, color: AppColors.indigo),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(sessions.first.title, style: AppText.label.copyWith(fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text('${Fmt.dayDate(sessions.first.startsAt)}, ${Fmt.time(sessions.first.startsAt)}', style: AppText.caption),
                                  if (sessions.first.className != null) Text(sessions.first.className!, style: AppText.caption.copyWith(color: AppColors.indigo)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: SectionHeader(title: 'Tugas mendatang', actionLabel: 'Semua tugas', onAction: () => context.read<ShellTabs>().go(2)),
              ),
              if (due.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(child: Text('Tidak ada tugas yang jatuh tempo dalam 7 hari.', style: AppText.bodyMuted)),
                )
              else
                for (final a in due.take(3))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: AppCard(
                      onTap: () => _push(AssignmentDetailScreen(assignmentId: a.id)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.title, style: AppText.label.copyWith(fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                Text(a.className ?? '', style: AppText.caption.copyWith(color: AppColors.indigo)),
                              ],
                            ),
                          ),
                          Text(Fmt.dateTime(a.deadline), style: AppText.caption),
                        ],
                      ),
                    ),
                  ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: SectionHeader(title: 'Pengumuman terbaru', actionLabel: 'Semua', onAction: () => _push(const AnnouncementsScreen())),
              ),
              if (announcements.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(child: Text('Belum ada pengumuman.', style: AppText.bodyMuted)),
                )
              else
                for (final a in announcements)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: AppCard(
                      onTap: () => _push(AnnouncementDetailScreen(announcementId: a.id)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.scopeLabel, style: AppText.caption.copyWith(color: AppColors.indigo)),
                          Text(a.title, style: AppText.label.copyWith(fontSize: 14)),
                          Text(a.body, style: AppText.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ),
              if (activity.isNotEmpty) ...[
                const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 8), child: SectionHeader(title: 'Aktivitas belajar')),
                for (final m in activity)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppColors.success),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Mengumpulkan ${Json.str(Json.map(m['assignment'])?['title']) ?? 'tugas'}'
                            '${Json.map(m['grade']) != null ? ', nilai ${Fmt.score(Json.doubleOf(Json.map(m['grade'])?['score']))}' : ''}',
                            style: AppText.body.copyWith(fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(Fmt.relative(Json.date(m['submitted_at'])), style: AppText.caption),
                      ],
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: AppColors.onNavyFaint, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppText.section.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(label, style: AppText.caption.copyWith(color: AppColors.onNavyMuted, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(14)),
              child: Padding(padding: const EdgeInsets.all(12), child: Icon(icon, color: AppColors.indigo)),
            ),
            const SizedBox(height: 6),
            Text(label, style: AppText.caption.copyWith(color: AppColors.textPrimary, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
