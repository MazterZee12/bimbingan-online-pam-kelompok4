import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/info_row.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/features/calendar/calendar_service.dart';
import 'package:bimbingan_online/models/session_model.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/screens/shared/session_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({super.key, required this.session});

  final SessionModel session;

  Future<void> _launch(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) Toast.show(context, 'Tautan tidak dapat dibuka.');
  }

  Future<void> _edit(BuildContext context) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => SessionFormScreen(existing: session)));
    if (changed == true && context.mounted) Navigator.pop(context, true);
  }

  Future<void> _delete(BuildContext context) async {
    final services = context.read<AppServices>();
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus sesi?',
      message: '"${session.title}" akan dihapus dari jadwal.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await services.sessions.delete(session.id);
      if (session.googleEventId != null && session.googleEventId!.isNotEmpty) {
        try {
          await CalendarService().deleteEvent(session.googleEventId!);
        } on CalendarException {
          if (context.mounted) Toast.show(context, 'Sesi dihapus, tetapi event Google Calendar gagal dihapus.');
        }
      }
      if (context.mounted) Navigator.pop(context, true);
    } catch (e) {
      if (context.mounted) Toast.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final staff = user != null && (user.isTutor || user.isAdmin);
    final s = session;
    final info = s.isLive
        ? const StatusInfo('Berlangsung', Tone.success)
        : (s.isOver ? const StatusInfo('Selesai', Tone.neutral) : const StatusInfo('Akan datang', Tone.indigo));

    return Scaffold(
      appBar: AppBars.basic(
        'Detail sesi',
        actions: [
          if (staff)
            PopupMenuButton<String>(
              onSelected: (v) => v == 'edit' ? _edit(context) : _delete(context),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah sesi')),
                PopupMenuItem(value: 'delete', child: Text('Hapus sesi')),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatusBadge(info),
          const SizedBox(height: 10),
          Text(s.title, style: AppText.heading),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(icon: Icons.event_outlined, text: Fmt.dayDate(s.startsAt)),
                const SizedBox(height: 6),
                InfoRow(icon: Icons.schedule_rounded, text: '${Fmt.time(s.startsAt)} sampai ${Fmt.time(s.endsAt)}'),
                if (s.className != null) ...[
                  const SizedBox(height: 6),
                  InfoRow(icon: Icons.menu_book_outlined, text: s.className!),
                ],
                if (s.description != null && s.description!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('Keterangan', style: AppText.label),
                  const SizedBox(height: 4),
                  Text(s.description!, style: AppText.body),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (s.hasMeet && !s.isOver)
            AppButton(label: 'Gabung Google Meet', icon: Icons.videocam_outlined, onPressed: () => _launch(context, Uri.parse(s.meetLink!))),
          if (!s.hasMeet && !s.isOver)
            const Text('Tautan Google Meet belum tersedia untuk sesi ini.', style: AppText.bodyMuted),
          if (!s.isOver) ...[
            const SizedBox(height: 10),
            AppButton(
              label: 'Tambahkan ke Google Calendar',
              icon: Icons.event_available_outlined,
              kind: AppButtonKind.secondary,
              onPressed: () => _launch(context, CalendarService.addToCalendarUri(s)),
            ),
          ],
          if (s.googleEventId != null && s.googleEventId!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.success),
                const SizedBox(width: 6),
                Text('Tercatat di Google Calendar tutor', style: AppText.caption.copyWith(color: AppColors.success)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
