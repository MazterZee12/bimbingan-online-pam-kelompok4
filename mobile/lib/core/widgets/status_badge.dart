import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.info, {super.key});

  StatusBadge.text(String label, Tone tone, {super.key}) : info = StatusInfo(label, tone);

  final StatusInfo info;

  Color get _foreground => switch (info.tone) {
        Tone.success => AppColors.success,
        Tone.warning => AppColors.warningDark,
        Tone.error => AppColors.error,
        Tone.info => AppColors.info,
        Tone.indigo => AppColors.indigo,
        Tone.neutral => AppColors.textSecondary,
      };

  Color get _background => switch (info.tone) {
        Tone.success => AppColors.successSoft,
        Tone.warning => AppColors.warningSoft,
        Tone.error => AppColors.errorSoft,
        Tone.info => AppColors.infoSoft,
        Tone.indigo => AppColors.indigoSoft,
        Tone.neutral => AppColors.slateSoft,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: _background, borderRadius: BorderRadius.circular(20)),
      child: Text(
        info.label,
        style: AppText.caption.copyWith(color: _foreground, fontWeight: FontWeight.w500),
      ),
    );
  }
}
