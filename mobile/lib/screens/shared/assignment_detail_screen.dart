import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/errors.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/assignment_tile.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/file_field.dart';
import 'package:bimbingan_online/core/widgets/file_pick.dart';
import 'package:bimbingan_online/core/widgets/info_row.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/screens/shared/assignment_form_screen.dart';
import 'package:bimbingan_online/screens/shared/submissions_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:bimbingan_online/services/download_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AssignmentDetailScreen extends StatefulWidget {
  const AssignmentDetailScreen({super.key, required this.assignmentId});

  final int assignmentId;

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<AssignmentModel> _provider =
      AsyncProvider<AssignmentModel>(() => _services.assignments.show(widget.assignmentId))..load();
  bool _busy = false;

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _openRemote(String url) async {
    setState(() => _busy = true);
    try {
      final files = context.read<DownloadService>();
      final path = await files.downloadUrl(url);
      await files.open(path);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(AssignmentModel a) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AssignmentFormScreen(classId: a.classId, existing: a)),
    );
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _delete(AssignmentModel a) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus tugas?',
      message: 'Tugas "${a.title}" beserta semua jawaban siswa akan dihapus.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (!ok) return;
    try {
      await _services.assignments.delete(a.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    }
  }

  Future<void> _submit(AssignmentModel a) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _SubmitSheet(assignment: a),
    );
    if (done == true) {
      if (mounted) Toast.show(context, 'Jawaban berhasil dikirim.');
      _provider.load(silent: true);
    }
  }

  Future<void> _board(AssignmentModel a) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => SubmissionsScreen(assignmentId: a.id)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();
    final staff = user.isTutor || user.isAdmin;

    return ChangeNotifierProvider<AsyncProvider<AssignmentModel>>.value(
      value: _provider,
      child: Consumer<AsyncProvider<AssignmentModel>>(
        builder: (context, p, _) {
          final a = p.data;
          return Scaffold(
            appBar: AppBars.basic(
              'Detail tugas',
              actions: [
                if (staff && a != null)
                  PopupMenuButton<String>(
                    onSelected: (v) => v == 'edit' ? _edit(a) : _delete(a),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah tugas')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus tugas')),
                    ],
                  ),
              ],
            ),
            body: a == null
                ? (p.error != null ? ErrorState(message: p.error!, onRetry: p.load) : const ListSkeleton(count: 3))
                : RefreshIndicator(
                    color: AppColors.indigo,
                    onRefresh: () => p.load(silent: true),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(a.title, style: AppText.heading),
                        const SizedBox(height: 12),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InfoRow(
                                icon: Icons.event_outlined,
                                text: 'Tenggat ${Fmt.dateTime(a.deadline)}',
                                color: a.isOverdue ? AppColors.error : null,
                              ),
                              const SizedBox(height: 6),
                              InfoRow(icon: Icons.flag_outlined, text: 'Bobot nilai ${AssignmentTile.weightText(a.weight)}'),
                              if (a.instruction != null && a.instruction!.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                const Text('Instruksi', style: AppText.label),
                                const SizedBox(height: 4),
                                Text(a.instruction!, style: AppText.body),
                              ],
                              if (a.attachmentUrl != null) ...[
                                const SizedBox(height: 14),
                                AppButton(
                                  label: a.attachmentName ?? 'Lampiran tugas',
                                  icon: Icons.attach_file_rounded,
                                  kind: AppButtonKind.secondary,
                                  loading: _busy,
                                  onPressed: () => _openRemote(a.attachmentUrl!),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (staff)
                          _StaffSection(assignment: a, onOpen: () => _board(a))
                        else
                          _StudentSection(assignment: a, busy: _busy, onSubmit: () => _submit(a), onOpenFile: _openRemote),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _StaffSection extends StatelessWidget {
  const _StaffSection({required this.assignment, required this.onOpen});

  final AssignmentModel assignment;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pengumpulan siswa', style: AppText.section),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _Count(label: 'Terkumpul', value: a.submissionsCount)),
              Expanded(child: _Count(label: 'Sudah dinilai', value: a.gradedCount)),
              Expanded(child: _Count(label: 'Perlu dinilai', value: a.pendingGrading, highlight: a.pendingGrading > 0)),
            ],
          ),
          const SizedBox(height: 14),
          AppButton(label: 'Lihat pengumpulan dan beri nilai', icon: Icons.grade_outlined, onPressed: onOpen),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.value, this.highlight = false});

  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$value', style: AppText.stat.copyWith(color: highlight ? AppColors.warningDark : AppColors.textPrimary)),
        Text(label, style: AppText.caption),
      ],
    );
  }
}

class _StudentSection extends StatelessWidget {
  const _StudentSection({required this.assignment, required this.busy, required this.onSubmit, required this.onOpenFile});

  final AssignmentModel assignment;
  final bool busy;
  final VoidCallback onSubmit;
  final Future<void> Function(String url) onOpenFile;

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    final s = a.mySubmission;
    final graded = s?.grade != null;
    final canEdit = !a.isOverdue && !graded;

    if (s == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: Text('Jawaban Anda', style: AppText.section)),
                StatusBadge(Status.submission(submitted: false, late: false, graded: false, overdue: a.isOverdue)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              a.isOverdue
                  ? 'Tenggat sudah lewat. Jawaban yang dikirim sekarang akan ditandai terlambat.'
                  : 'Unggah jawaban Anda dalam bentuk PDF, dokumen, gambar, atau ZIP.',
              style: AppText.bodyMuted,
            ),
            const SizedBox(height: 14),
            AppButton(
              label: a.isOverdue ? 'Kumpulkan (terlambat)' : 'Kumpulkan jawaban',
              icon: Icons.upload_file_outlined,
              onPressed: onSubmit,
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Jawaban Anda', style: AppText.section)),
              StatusBadge(Status.submission(submitted: true, late: s.isLate, graded: graded, overdue: a.isOverdue)),
            ],
          ),
          const SizedBox(height: 10),
          InfoRow(icon: Icons.schedule_rounded, text: 'Dikirim ${Fmt.dateTime(s.submittedAt)}'),
          if (s.note != null && s.note!.isNotEmpty) ...[
            const SizedBox(height: 4),
            InfoRow(icon: Icons.notes_rounded, text: s.note!),
          ],
          const SizedBox(height: 12),
          AppButton(
            label: s.fileName,
            icon: Icons.insert_drive_file_outlined,
            kind: AppButtonKind.secondary,
            loading: busy,
            onPressed: () => onOpenFile(s.fileUrl),
          ),
          if (graded) ...[
            const SizedBox(height: 14),
            DecoratedBox(
              decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(Fmt.score(s.grade!.score), style: AppText.stat.copyWith(color: AppColors.success)),
                        const Text('Nilai', style: AppText.caption),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Umpan balik tutor', style: AppText.label),
                          const SizedBox(height: 2),
                          Text(
                            (s.grade!.feedback == null || s.grade!.feedback!.isEmpty) ? 'Tidak ada catatan.' : s.grade!.feedback!,
                            style: AppText.body,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (canEdit) ...[
            const SizedBox(height: 12),
            AppButton(label: 'Ubah jawaban', kind: AppButtonKind.text, onPressed: onSubmit),
          ],
        ],
      ),
    );
  }
}

class _SubmitSheet extends StatefulWidget {
  const _SubmitSheet({required this.assignment});

  final AssignmentModel assignment;

  @override
  State<_SubmitSheet> createState() => _SubmitSheetState();
}

class _SubmitSheetState extends State<_SubmitSheet> {
  final _note = TextEditingController();
  LocalFile? _file;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await FilePick.document();
    if (picked != null) setState(() => _file = picked);
  }

  Future<void> _send() async {
    final a = widget.assignment;
    if (_file == null) {
      setState(() => _error = 'Pilih file jawaban terlebih dahulu.');
      return;
    }
    if (a.isOverdue && a.mySubmission == null) {
      final ok = await ConfirmDialog.show(
        context,
        title: 'Tenggat sudah lewat',
        message: 'Jawaban akan ditandai terlambat dan tidak dapat diubah lagi. Lanjutkan?',
        confirmLabel: 'Kirim',
      );
      if (!ok || !mounted) return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await context.read<AppServices>().assignments.submit(a.id, filePath: _file!.path, note: _note.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = Errors.text(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.assignment.mySubmission == null ? 'Kumpulkan jawaban' : 'Ubah jawaban', style: AppText.section),
          const SizedBox(height: 16),
          FileField(label: 'File jawaban', file: _file, onPick: _pick, onClear: () => setState(() => _file = null)),
          const SizedBox(height: 14),
          AppTextField(controller: _note, label: 'Catatan untuk tutor (opsional)', maxLines: 3),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: AppText.caption.copyWith(color: AppColors.error)),
          ],
          const SizedBox(height: 20),
          AppButton(label: 'Kirim jawaban', loading: _sending, onPressed: _send),
        ],
      ),
    );
  }
}
