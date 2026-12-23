import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/errors.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/assignment_tile.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/avatar.dart';
import 'package:bimbingan_online/core/widgets/section_header.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/models/submission_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:bimbingan_online/services/download_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class _BoardData {
  const _BoardData(this.assignment, this.board);

  final AssignmentModel assignment;
  final SubmissionBoard board;
}

/// F10: daftar pengumpulan per tugas, siswa yang belum mengumpulkan, dan pemberian nilai.
class SubmissionsScreen extends StatefulWidget {
  const SubmissionsScreen({super.key, required this.assignmentId});

  final int assignmentId;

  @override
  State<SubmissionsScreen> createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends State<SubmissionsScreen> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<_BoardData> _provider = AsyncProvider<_BoardData>(() async {
    final assignment = _services.assignments.show(widget.assignmentId);
    final board = _services.assignments.board(widget.assignmentId);
    return _BoardData(await assignment, await board);
  })..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _grade(AssignmentModel assignment, SubmissionModel submission) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _GradeSheet(assignment: assignment, submission: submission),
    );
    if (done == true) _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Pengumpulan tugas'),
      body: AsyncView<_BoardData>(
        provider: _provider,
        builder: (context, data) {
          final subs = data.board.submissions;
          final missing = data.board.notSubmitted;
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Text(data.assignment.title, style: AppText.title),
              const SizedBox(height: 2),
              Text('Tenggat ${Fmt.dateTime(data.assignment.deadline)} • bobot ${AssignmentTile.weightText(data.assignment.weight)}', style: AppText.caption),
              const SizedBox(height: 16),
              SectionHeader(title: 'Sudah mengumpulkan (${subs.length})'),
              const SizedBox(height: 8),
              if (subs.isEmpty) const AppCard(child: Text('Belum ada siswa yang mengumpulkan.', style: AppText.bodyMuted)),
              for (final s in subs) ...[
                AppCard(
                  onTap: () => _grade(data.assignment, s),
                  child: Row(
                    children: [
                      Avatar(name: s.studentName ?? '?'),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.studentName ?? 'Siswa', style: AppText.label.copyWith(fontSize: 14)),
                            Text('Dikirim ${Fmt.dateTime(s.submittedAt)}', style: AppText.caption),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (s.grade != null)
                            Text(Fmt.score(s.grade!.score), style: AppText.section.copyWith(color: AppColors.success))
                          else
                            StatusBadge.text('Belum dinilai', Tone.warning),
                          if (s.isLate) ...[
                            const SizedBox(height: 4),
                            StatusBadge.text('Terlambat', Tone.error),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
              SectionHeader(title: 'Belum mengumpulkan (${missing.length})'),
              const SizedBox(height: 8),
              if (missing.isEmpty) const AppCard(child: Text('Semua siswa sudah mengumpulkan.', style: AppText.bodyMuted)),
              for (final m in missing) ...[
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Avatar(name: '${m['name'] ?? '?'}', size: 34, background: AppColors.slateSoft, foreground: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Expanded(child: Text('${m['name'] ?? ''}', style: AppText.body)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _GradeSheet extends StatefulWidget {
  const _GradeSheet({required this.assignment, required this.submission});

  final AssignmentModel assignment;
  final SubmissionModel submission;

  @override
  State<_GradeSheet> createState() => _GradeSheetState();
}

class _GradeSheetState extends State<_GradeSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _score = TextEditingController(
    text: widget.submission.grade == null ? '' : Fmt.score(widget.submission.grade!.score),
  );
  late final TextEditingController _feedback = TextEditingController(text: widget.submission.grade?.feedback ?? '');
  bool _saving = false;
  bool _opening = false;
  String? _error;

  @override
  void dispose() {
    _score.dispose();
    _feedback.dispose();
    super.dispose();
  }

  Future<void> _openFile() async {
    setState(() => _opening = true);
    try {
      final files = context.read<DownloadService>();
      final path = await files.downloadUrl(widget.submission.fileUrl);
      await files.open(path);
    } catch (e) {
      if (mounted) setState(() => _error = Errors.text(e));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<AppServices>().assignments.grade(
            widget.submission.id,
            score: double.parse(_score.text.trim()),
            feedback: _feedback.text.trim().isEmpty ? null : _feedback.text.trim(),
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = Errors.text(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.submission;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Penilaian: ${s.studentName ?? 'Siswa'}', style: AppText.section),
              const SizedBox(height: 4),
              Text('Dikirim ${Fmt.dateTime(s.submittedAt)}${s.isLate ? ' (terlambat)' : ''}', style: AppText.caption),
              if (s.note != null && s.note!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('Catatan siswa: ${s.note}', style: AppText.bodyMuted),
              ],
              const SizedBox(height: 14),
              AppButton(label: s.fileName, icon: Icons.insert_drive_file_outlined, kind: AppButtonKind.secondary, loading: _opening, onPressed: _openFile),
              const SizedBox(height: 16),
              AppTextField(
                controller: _score,
                label: 'Nilai (0 sampai 100)',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.grade_outlined,
                validator: (v) => Validators.number(v, label: 'Nilai', min: 0, max: 100),
              ),
              const SizedBox(height: 14),
              AppTextField(controller: _feedback, label: 'Umpan balik (opsional)', maxLines: 3),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: AppText.caption.copyWith(color: AppColors.error)),
              ],
              const SizedBox(height: 20),
              AppButton(label: 'Simpan nilai', loading: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
