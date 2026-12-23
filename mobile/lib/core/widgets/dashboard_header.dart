import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:flutter/material.dart';

/// Header biru tua di bagian atas dashboard: sapaan, nama, tombol kanan (lonceng), dan konten opsional di bawahnya.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.name, required this.subtitle, this.trailing, this.bottom});

  final String name;
  final String subtitle;
  final Widget? trailing;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 12, 24),
      decoration: const BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subtitle, style: AppText.caption.copyWith(color: AppColors.onNavyMuted)),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.title.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (bottom != null) ...[
            const SizedBox(height: 18),
            Padding(padding: const EdgeInsets.only(right: 8), child: bottom!),
          ],
        ],
      ),
    );
  }
}
