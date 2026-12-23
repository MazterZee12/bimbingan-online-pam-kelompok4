import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/announcement_model.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/screens/shared/announcement_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Halaman penuh pengumuman. Dengan classId hanya menampilkan pengumuman kelas tersebut.
class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key, this.classId});

  final int? classId;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final staff = user != null && (user.isAdmin || user.isTutor);
    return Scaffold(
      appBar: AppBars.basic('Pengumuman'),
      body: AnnouncementsView(classId: classId, canManage: staff),
    );
  }
}

/// F11 (admin dan tutor mengelola) dan F12 (siswa membaca). Dipakai juga sebagai tab di detail kelas.
class AnnouncementsView extends StatefulWidget {
  const AnnouncementsView({super.key, this.classId, required this.canManage});

  final int? classId;
  final bool canManage;

  @override
  State<AnnouncementsView> createState() => _AnnouncementsViewState();
}

class _AnnouncementsViewState extends State<AnnouncementsView> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<AnnouncementModel>> _provider =
      AsyncProvider<List<AnnouncementModel>>(() => _services.announcements.list(classId: widget.classId))..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  bool _editable(AnnouncementModel a, UserModel? user) {
    if (user == null) return false;
    return user.isAdmin || (user.isTutor && !a.isGeneral);
  }

  Future<void> _form({AnnouncementModel? existing}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AnnouncementFormScreen(existing: existing, classId: widget.classId)),
    );
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _open(AnnouncementModel a) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => AnnouncementDetailScreen(announcementId: a.id)));
  }

  Future<void> _delete(AnnouncementModel a) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus pengumuman?',
      message: '"${a.title}" akan dihapus.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (!ok) return;
    try {
      await _services.announcements.delete(a.id);
      _provider.load(silent: true);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Column(
      children: [
        if (widget.canManage)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: AppButton(label: 'Buat pengumuman', icon: Icons.add_rounded, kind: AppButtonKind.secondary, onPressed: () => _form()),
          ),
        Expanded(
          child: AsyncView<List<AnnouncementModel>>(
            provider: _provider,
            isEmpty: (items) => items.isEmpty,
            emptyIcon: Icons.campaign_outlined,
            emptyTitle: 'Belum ada pengumuman',
            emptyMessage: 'Pengumuman umum dan pengumuman kelas akan tampil di sini.',
            builder: (context, items) => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final a = items[i];
                return AppCard(
                  onTap: () => _open(a),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge.text(a.scopeLabel, a.isGeneral ? Tone.indigo : Tone.info),
                          const Spacer(),
                          Text(Fmt.relative(a.createdAt), style: AppText.caption),
                          if (widget.canManage && _editable(a, user))
                            PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              onSelected: (v) => v == 'edit' ? _form(existing: a) : _delete(a),
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                                PopupMenuItem(value: 'delete', child: Text('Hapus')),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(a.title, style: AppText.section.copyWith(fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(a.body, style: AppText.bodyMuted, maxLines: 2, overflow: TextOverflow.ellipsis),
                      if (a.authorName != null) ...[
                        const SizedBox(height: 8),
                        Text('Oleh ${a.authorName}', style: AppText.caption),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class AnnouncementDetailScreen extends StatefulWidget {
  const AnnouncementDetailScreen({super.key, required this.announcementId});

  final int announcementId;

  @override
  State<AnnouncementDetailScreen> createState() => _AnnouncementDetailScreenState();
}

class _AnnouncementDetailScreenState extends State<AnnouncementDetailScreen> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<AnnouncementModel> _provider =
      AsyncProvider<AnnouncementModel>(() => _services.announcements.show(widget.announcementId))..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Detail pengumuman'),
      body: ChangeNotifierProvider<AsyncProvider<AnnouncementModel>>.value(
        value: _provider,
        child: Consumer<AsyncProvider<AnnouncementModel>>(
          builder: (context, p, _) {
            final a = p.data;
            if (a == null) {
              return p.error != null ? ErrorState(message: p.error!, onRetry: p.load) : const ListSkeleton(count: 2);
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    StatusBadge.text(a.scopeLabel, a.isGeneral ? Tone.indigo : Tone.info),
                    const SizedBox(width: 10),
                    Text(Fmt.dateTime(a.createdAt), style: AppText.caption),
                  ],
                ),
                const SizedBox(height: 12),
                Text(a.title, style: AppText.heading),
                if (a.authorName != null) ...[
                  const SizedBox(height: 4),
                  Text('Oleh ${a.authorName}', style: AppText.caption),
                ],
                const SizedBox(height: 16),
                AppCard(child: Text(a.body, style: AppText.body)),
              ],
            );
          },
        ),
      ),
    );
  }
}
