import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/info_row.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:flutter/material.dart';

class ClassCard extends StatelessWidget {
  const ClassCard({super.key, required this.model, this.onTap, this.showEnrollment = false, this.showActive = false});

  final ClassModel model;
  final VoidCallback? onTap;
  final bool showEnrollment;
  final bool showActive;

  @override
  Widget build(BuildContext context) {
    final enrollment = model.myEnrollmentStatus;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(12)),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(Icons.menu_book_rounded, color: AppColors.indigo, size: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(model.name, style: AppText.section.copyWith(fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('${model.subject} • ${model.level}', style: AppText.caption),
                  ],
                ),
              ),
              if (showEnrollment && enrollment != null)
                StatusBadge(Status.enrollment(enrollment))
              else if (showActive)
                StatusBadge(Status.classActive(model.isActive)),
            ],
          ),
          const SizedBox(height: 12),
          if (model.tutorName != null) ...[
            InfoRow(icon: Icons.person_outline_rounded, text: model.tutorName!),
            const SizedBox(height: 6),
          ],
          if (model.schedule != null && model.schedule!.isNotEmpty) ...[
            InfoRow(icon: Icons.schedule_rounded, text: model.schedule!),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              Expanded(child: InfoRow(icon: Icons.payments_outlined, text: Fmt.rupiah(model.fee))),
              Text(
                model.isFull ? 'Kuota penuh' : '${model.seatsLeft} kursi tersisa',
                style: AppText.caption.copyWith(color: model.isFull ? AppColors.error : AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
