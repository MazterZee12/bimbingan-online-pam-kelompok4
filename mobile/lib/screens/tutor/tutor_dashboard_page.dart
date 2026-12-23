import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/avatar.dart';
import 'package:bimbingan_online/core/widgets/class_picker.dart';
import 'package:bimbingan_online/core/widgets/dashboard_header.dart';
import 'package:bimbingan_online/core/widgets/notification_bell.dart';
import 'package:bimbingan_online/core/widgets/section_header.dart';
import 'package:bimbingan_online/core/widgets/stat_tile.dart';
import 'package:bimbingan_online/models/session_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/providers/shell_tabs.dart';
import 'package:bimbingan_online/screens/shared/announcement_form_screen.dart';
import 'package:bimbingan_online/screens/shared/assignment_form_screen.dart';
import 'package:bimbingan_online/screens/shared/material_form_screen.dart';
import 'package:bimbingan_online/screens/shared/schedule_screen.dart';
import 'package:bimbingan_online/screens/shared/session_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/session_form_screen.dart';
import 'package:bimbingan_online/screens/shared/submissions_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TutorDashboardPage extends StatefulWidget {
  const TutorDashboardPage({super.key});

  @override
  State<TutorDashboardPage> createState() => _TutorDashboardPageState();
}

class _TutorDashboardPageState extends State<TutorDashboardPage> {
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

  Future<void> _withClass(String title, Widget Function(int classId) page) async {
    final cls = await ClassPicker.pick(context, _services, title: title);
    if (cls != null && mounted) _push(page(cls.id));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      body: AsyncView<Map<String, dynamic>>(
        provider: _provider,
        builder: (context, d) {
          final sessions = Json.list(d['upcoming_sessions']).map(SessionModel.fromJson).toList();
          final recent = Json.list(d['recent_submissions']);
          final toGrade = recent.where((m) => Json.map(m['grade']) == null).toList();
          final pending = Json.intOf(d['to_grade']) ?? 0;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              DashboardHeader(
                name: user?.name ?? '',
                subtitle: '${Fmt.greeting()}, Tutor',
                trailing: const NotificationBell(onDark: true),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    Expanded(child: StatTile(icon: Icons.menu_book_outlined, label: 'Kelas diampu', value: '${Json.intOf(d['classes']) ?? 0}', onTap: () => context.read<ShellTabs>().go(1))),
                    const SizedBox(width: 10),
                    Expanded(child: StatTile(icon: Icons.groups_outlined, label: 'Siswa aktif', value: '${Json.intOf(d['students']) ?? 0}', color: AppColors.info)),
                    const SizedBox(width: 10),
                    Expanded(child: StatTile(icon: Icons.grade_outlined, label: 'Perlu dinilai', value: '$pending', color: AppColors.warning, onTap: () => context.read<ShellTabs>().go(3))),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: SectionHeader(title: 'Aksi cepat'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _Action(icon: Icons.assignment_add, label: 'Buat tugas', onTap: () => _withClass('Buat tugas untuk kelas', (id) => AssignmentFormScreen(classId: id)))),
                        const SizedBox(width: 10),
                        Expanded(child: _Action(icon: Icons.upload_file_outlined, label: 'Tambah materi', onTap: () => _withClass('Tambah materi untuk kelas', (id) => MaterialFormScreen(classId: id)))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _Action(icon: Icons.campaign_outlined, label: 'Pengumuman kelas', onTap: () => _withClass('Pengumuman untuk kelas', (id) => AnnouncementFormScreen(classId: id)))),
                        const SizedBox(width: 10),
                        Expanded(child: _Action(icon: Icons.video_call_outlined, label: 'Buat sesi', onTap: () => _withClass('Sesi untuk kelas', (id) => SessionFormScreen(classId: id)))),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: SectionHeader(title: 'Sesi berikutnya', actionLabel: 'Jadwal', onAction: () => _push(const ScheduleScreen())),
              ),
              if (sessions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(child: Text('Belum ada sesi bimbingan terjadwal.', style: AppText.bodyMuted)),
                )
              else
                for (final s in sessions.take(3))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: AppCard(
                      onTap: () => _push(SessionDetailScreen(session: s)),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 62,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(Fmt.time(s.startsAt), style: AppText.section),
                                Text('${s.startsAt.day} ${Fmt.monthYear(s.startsAt).split(' ').first}', style: AppText.caption),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.title, style: AppText.label.copyWith(fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                Text(s.className ?? '', style: AppText.caption.copyWith(color: AppColors.indigo)),
                              ],
                            ),
                          ),
                          if (s.hasMeet) const Icon(Icons.videocam_outlined, color: AppColors.indigo),
                        ],
                      ),
                    ),
                  ),
              const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 8), child: SectionHeader(title: 'Perlu dinilai')),
              if (toGrade.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(child: Text('Semua jawaban terbaru sudah dinilai.', style: AppText.bodyMuted)),
                )
              else
                for (final m in toGrade)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: AppCard(
                      onTap: () => _push(SubmissionsScreen(assignmentId: Json.intOf(m['assignment_id']) ?? 0)),
                      child: Row(
                        children: [
                          Avatar(name: Json.str(Json.map(m['user'])?['name']) ?? '?'),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(Json.str(Json.map(m['user'])?['name']) ?? 'Siswa', style: AppText.label.copyWith(fontSize: 14)),
                                Text(
                                  '${Json.str(Json.map(m['assignment'])?['title']) ?? 'Tugas'} • ${Json.str(Json.map(Json.map(m['assignment'])?['class_room'])?['name']) ?? ''}',
                                  style: AppText.caption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Text(Fmt.relative(Json.date(m['submitted_at'])), style: AppText.caption),
                        ],
                      ),
                    ),
                  ),
              if (recent.isNotEmpty) ...[
                const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 8), child: SectionHeader(title: 'Aktivitas siswa terbaru')),
                for (final m in recent)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Row(
                      children: [
                        const Icon(Icons.history_rounded, size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${Json.str(Json.map(m['user'])?['name']) ?? 'Siswa'} mengumpulkan ${Json.str(Json.map(m['assignment'])?['title']) ?? 'tugas'}',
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

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.indigo, size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: AppText.label.copyWith(fontSize: 13), maxLines: 2)),
        ],
      ),
    );
  }
}
