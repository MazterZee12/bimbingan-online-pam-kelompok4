import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/section_header.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/models/session_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/screens/shared/session_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/session_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Halaman penuh jadwal bimbingan untuk pengguna yang sedang login.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBars.basic('Jadwal bimbingan'),
      body: ScheduleBody(canManage: user?.isTutor ?? false),
    );
  }
}

/// F14: kalender mingguan sesi bimbingan. Dengan classId hanya menampilkan sesi satu kelas.
class ScheduleBody extends StatefulWidget {
  const ScheduleBody({super.key, this.classId, required this.canManage});

  final int? classId;
  final bool canManage;

  @override
  State<ScheduleBody> createState() => _ScheduleBodyState();
}

class _ScheduleBodyState extends State<ScheduleBody> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<SessionModel>> _provider = AsyncProvider<List<SessionModel>>(
    () => widget.classId == null ? _services.sessions.list() : _services.sessions.byClass(widget.classId!),
  )..load();

  DateTime _selected = DateTime.now();
  int _weekOffset = 0;

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  DateTime get _weekStart {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    return monday.add(Duration(days: 7 * _weekOffset));
  }

  void _moveWeek(int delta) {
    setState(() {
      _weekOffset += delta;
      _selected = _weekStart;
    });
  }

  void _today() {
    setState(() {
      _weekOffset = 0;
      _selected = DateTime.now();
    });
  }

  Future<void> _create() async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => SessionFormScreen(classId: widget.classId)));
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _open(SessionModel s) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => SessionDetailScreen(session: s)));
    if (changed == true) _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<SessionModel>>(
      provider: _provider,
      builder: (context, sessions) {
        final start = _weekStart;
        final days = [for (var i = 0; i < 7; i++) start.add(Duration(days: i))];
        final onDay = sessions.where((s) => Fmt.sameDay(s.startsAt, _selected)).toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        final upcoming = sessions.where((s) => !s.isOver && !Fmt.sameDay(s.startsAt, _selected)).take(5).toList();

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.canManage) ...[
              AppButton(label: 'Buat sesi bimbingan', icon: Icons.add_rounded, kind: AppButtonKind.secondary, onPressed: _create),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                IconButton(onPressed: () => _moveWeek(-1), icon: const Icon(Icons.chevron_left_rounded)),
                Expanded(
                  child: Text(Fmt.monthYear(start.add(const Duration(days: 3))), textAlign: TextAlign.center, style: AppText.section),
                ),
                IconButton(onPressed: () => _moveWeek(1), icon: const Icon(Icons.chevron_right_rounded)),
                TextButton(onPressed: _today, child: const Text('Hari ini')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayChip(
                      day: day,
                      selected: Fmt.sameDay(day, _selected),
                      hasSession: sessions.any((s) => Fmt.sameDay(s.startsAt, day)),
                      onTap: () => setState(() => _selected = day),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SectionHeader(title: Fmt.dayDate(_selected)),
            const SizedBox(height: 8),
            if (onDay.isEmpty)
              const AppCard(child: Text('Tidak ada sesi pada hari ini.', style: AppText.bodyMuted))
            else
              for (final s in onDay) ...[
                _SessionTile(session: s, showClass: widget.classId == null, onTap: () => _open(s)),
                const SizedBox(height: 10),
              ],
            if (upcoming.isNotEmpty) ...[
              const SizedBox(height: 14),
              const SectionHeader(title: 'Sesi berikutnya'),
              const SizedBox(height: 8),
              for (final s in upcoming) ...[
                _SessionTile(session: s, showClass: widget.classId == null, onTap: () => _open(s), showDate: true),
                const SizedBox(height: 10),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.selected, required this.hasSession, required this.onTap});

  final DateTime day;
  final bool selected;
  final bool hasSession;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.indigo : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.indigo : AppColors.border),
        ),
        child: Column(
          children: [
            Text(Fmt.dayShort(day), style: AppText.caption.copyWith(color: selected ? AppColors.onNavyMuted : AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text('${day.day}', style: AppText.label.copyWith(fontSize: 15, color: selected ? Colors.white : AppColors.textPrimary)),
            const SizedBox(height: 4),
            CircleAvatar(radius: 2.5, backgroundColor: hasSession ? (selected ? Colors.white : AppColors.indigo) : Colors.transparent),
          ],
        ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session, required this.showClass, required this.onTap, this.showDate = false});

  final SessionModel session;
  final bool showClass;
  final bool showDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final info = s.isLive
        ? const StatusInfo('Berlangsung', Tone.success)
        : (s.isOver ? const StatusInfo('Selesai', Tone.neutral) : const StatusInfo('Akan datang', Tone.indigo));
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fmt.time(s.startsAt), style: AppText.section),
                Text(Fmt.time(s.endsAt), style: AppText.caption),
                if (showDate) Text('${s.startsAt.day} ${Fmt.monthYear(s.startsAt).split(' ').first}', style: AppText.caption),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.title, style: AppText.label.copyWith(fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                if (showClass && s.className != null) Text(s.className!, style: AppText.caption.copyWith(color: AppColors.indigo)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    StatusBadge(info),
                    if (s.hasMeet && !s.isOver) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.videocam_outlined, size: 16, color: AppColors.indigo),
                      const SizedBox(width: 4),
                      Text('Meet', style: AppText.caption.copyWith(color: AppColors.indigo)),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
