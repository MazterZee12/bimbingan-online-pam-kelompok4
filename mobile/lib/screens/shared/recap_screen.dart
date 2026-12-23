import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/assignment_tile.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/avatar.dart';
import 'package:bimbingan_online/core/widgets/bar_chart_mini.dart';
import 'package:bimbingan_online/core/widgets/section_header.dart';
import 'package:bimbingan_online/core/widgets/stat_tile.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/recap_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:bimbingan_online/services/download_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RecapScreen extends StatelessWidget {
  const RecapScreen({super.key, required this.classId, required this.className});

  final int classId;
  final String className;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Rekap nilai'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Align(alignment: Alignment.centerLeft, child: Text(className, style: AppText.title)),
          ),
          Expanded(child: RecapBody(classId: classId)),
        ],
      ),
    );
  }
}

/// F13: rekap nilai satu kelas. Siswa melihat dirinya sendiri, tutor melihat semua siswa. Dapat diekspor ke PDF.
class RecapBody extends StatefulWidget {
  const RecapBody({super.key, required this.classId});

  final int classId;

  @override
  State<RecapBody> createState() => _RecapBodyState();
}

class _RecapBodyState extends State<RecapBody> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<ClassRecap> _provider = AsyncProvider<ClassRecap>(() => _services.recaps.ofClass(widget.classId))..load();
  bool _exporting = false;

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      final pdf = await _services.recaps.pdf(widget.classId);
      if (!mounted) return;
      final files = context.read<DownloadService>();
      final path = await files.saveBytes(pdf.fileName, pdf.bytes);
      await files.open(path);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = context.watch<AuthProvider>().user?.isSiswa ?? false;
    return AsyncView<ClassRecap>(
      provider: _provider,
      isEmpty: (r) => r.students.isEmpty,
      emptyIcon: Icons.assessment_outlined,
      emptyTitle: 'Belum ada data nilai',
      emptyMessage: 'Rekap muncul setelah ada peserta aktif dan tugas yang dinilai.',
      builder: (context, recap) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          AppButton(
            label: 'Ekspor rekap ke PDF',
            icon: Icons.picture_as_pdf_outlined,
            kind: AppButtonKind.secondary,
            loading: _exporting,
            onPressed: _export,
          ),
          const SizedBox(height: 16),
          if (isStudent) ..._studentView(recap.students.first) else ..._staffView(recap),
        ],
      ),
    );
  }

  List<Widget> _studentView(StudentRecap s) {
    final graded = s.items.where((i) => i.score != null).toList();
    return [
      Row(
        children: [
          Expanded(child: StatTile(icon: Icons.stacked_line_chart_rounded, label: 'Rata rata', value: s.summary.average == null ? 'Belum ada' : Fmt.score(s.summary.average))),
          const SizedBox(width: 10),
          Expanded(child: StatTile(icon: Icons.workspace_premium_outlined, label: 'Nilai akhir', value: s.summary.finalScore == null ? 'Belum ada' : Fmt.score(s.summary.finalScore), color: AppColors.success)),
          const SizedBox(width: 10),
          Expanded(child: StatTile(icon: Icons.task_alt_rounded, label: 'Dinilai', value: '${s.summary.graded}/${s.summary.total}', color: AppColors.info)),
        ],
      ),
      if (graded.isNotEmpty) ...[
        const SizedBox(height: 20),
        const SectionHeader(title: 'Perkembangan nilai'),
        const SizedBox(height: 8),
        AppCard(
          child: BarChartMini(
            values: [for (final i in graded) i.score!],
            labels: [for (var n = 0; n < graded.length; n++) 'T${n + 1}'],
            maxValue: 100,
          ),
        ),
      ],
      const SizedBox(height: 20),
      const SectionHeader(title: 'Nilai per tugas'),
      const SizedBox(height: 8),
      for (final item in s.items) ...[_ItemCard(item: item), const SizedBox(height: 10)],
    ];
  }

  List<Widget> _staffView(ClassRecap recap) {
    return [
      SectionHeader(title: 'Nilai siswa (${recap.students.length})'),
      const SizedBox(height: 8),
      for (final s in recap.students) ...[_StudentCard(recap: s), const SizedBox(height: 10)],
    ];
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item});

  final RecapItem item;

  @override
  Widget build(BuildContext context) {
    final String status;
    if (item.score != null) {
      status = Fmt.score(item.score);
    } else if (item.submitted) {
      status = 'Menunggu nilai';
    } else {
      status = 'Belum dikumpulkan';
    }
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppText.label.copyWith(fontSize: 14)),
                Text('Bobot ${AssignmentTile.weightText(item.weight)}${item.isLate ? ' • terlambat' : ''}', style: AppText.caption),
                if (item.feedback != null && item.feedback!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Umpan balik: ${item.feedback}', style: AppText.bodyMuted.copyWith(fontSize: 13)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            status,
            style: item.score != null ? AppText.title.copyWith(color: AppColors.success) : AppText.caption,
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({required this.recap});

  final StudentRecap recap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        leading: Avatar(name: recap.name),
        title: Text(recap.name, style: AppText.label.copyWith(fontSize: 14)),
        subtitle: Text(
          'Rata rata ${recap.summary.average == null ? 'belum ada' : Fmt.score(recap.summary.average)} • akhir ${recap.summary.finalScore == null ? 'belum ada' : Fmt.score(recap.summary.finalScore)}',
          style: AppText.caption,
        ),
        children: [
          for (final item in recap.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(item.title, style: AppText.body)),
                  Text(
                    item.score != null ? Fmt.score(item.score) : (item.submitted ? 'Menunggu' : 'Kosong'),
                    style: AppText.label.copyWith(color: item.score != null ? AppColors.success : AppColors.textSecondary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
