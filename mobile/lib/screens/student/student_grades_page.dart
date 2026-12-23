import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/progress_bar.dart';
import 'package:bimbingan_online/models/recap_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/shared/recap_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F13: ringkasan nilai akhir per kelas. Ketuk untuk melihat rincian dan mengekspor PDF.
class StudentGradesPage extends StatefulWidget {
  const StudentGradesPage({super.key});

  @override
  State<StudentGradesPage> createState() => _StudentGradesPageState();
}

class _StudentGradesPageState extends State<StudentGradesPage> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<ClassGradeSummary>> _provider =
      AsyncProvider<List<ClassGradeSummary>>(() => _services.recaps.mine())..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Nilai'),
      body: AsyncView<List<ClassGradeSummary>>(
        provider: _provider,
        isEmpty: (items) => items.isEmpty,
        emptyIcon: Icons.grade_outlined,
        emptyTitle: 'Belum ada nilai',
        emptyMessage: 'Nilai tampil setelah Anda mengikuti kelas dan tugas dinilai tutor.',
        builder: (context, items) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final g = items[i];
            final progress = g.summary.total == 0 ? 0.0 : g.summary.graded / g.summary.total;
            return AppCard(
              onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => RecapScreen(classId: g.classId, className: g.className))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.className, style: AppText.section.copyWith(fontSize: 15)),
                  Text(g.subject, style: AppText.caption),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _Number(label: 'Nilai akhir', value: g.summary.finalScore == null ? 'Belum ada' : Fmt.score(g.summary.finalScore), color: AppColors.success)),
                      Expanded(child: _Number(label: 'Rata rata', value: g.summary.average == null ? 'Belum ada' : Fmt.score(g.summary.average))),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppProgressBar(value: progress, color: AppColors.info),
                  const SizedBox(height: 6),
                  Text('${g.summary.graded} dari ${g.summary.total} tugas sudah dinilai', style: AppText.caption),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.label, required this.value, this.color = AppColors.textPrimary});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppText.title.copyWith(color: color)),
        Text(label, style: AppText.caption),
      ],
    );
  }
}
