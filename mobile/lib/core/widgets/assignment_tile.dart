import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/info_row.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:flutter/material.dart';

/// Kartu tugas. Tampilan siswa menunjukkan status pengumpulan, tampilan tutor menunjukkan jumlah yang perlu dinilai.
class AssignmentTile extends StatelessWidget {
  const AssignmentTile({
    super.key,
    required this.assignment,
    required this.studentView,
    required this.onTap,
    this.showClass = false,
  });

  final AssignmentModel assignment;
  final bool studentView;
  final VoidCallback onTap;
  final bool showClass;

  static String weightText(double w) => w == w.roundToDouble() ? w.toStringAsFixed(0) : w.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    final mine = a.mySubmission;
    final info = Status.submission(
      submitted: mine != null,
      late: mine?.isLate ?? false,
      graded: mine?.grade != null,
      overdue: a.isOverdue,
    );
    final overdueOpen = studentView && a.isOverdue && mine == null;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(a.title, style: AppText.section.copyWith(fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              if (studentView)
                StatusBadge(info)
              else if (a.pendingGrading > 0)
                StatusBadge.text('${a.pendingGrading} perlu dinilai', Tone.warning),
            ],
          ),
          if (showClass && a.className != null) ...[
            const SizedBox(height: 2),
            Text(a.className!, style: AppText.caption.copyWith(color: AppColors.indigo)),
          ],
          const SizedBox(height: 10),
          InfoRow(
            icon: Icons.event_outlined,
            text: 'Tenggat ${Fmt.dateTime(a.deadline)}',
            color: overdueOpen ? AppColors.error : null,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: InfoRow(icon: Icons.flag_outlined, text: 'Bobot ${weightText(a.weight)}')),
              if (!studentView) Text('${a.submissionsCount} terkumpul', style: AppText.caption),
              if (studentView && mine?.grade != null)
                Text('Nilai ${Fmt.score(mine!.grade!.score)}', style: AppText.label.copyWith(color: AppColors.success)),
            ],
          ),
        ],
      ),
    );
  }
}
