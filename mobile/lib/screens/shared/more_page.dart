import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/avatar.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/screens/shared/profile_edit_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MoreItem {
  const MoreItem({required this.icon, required this.label, required this.onTap, this.subtitle});

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
}

/// Halaman profil dan menu tambahan (Lainnya untuk admin dan tutor, Profil untuk siswa).
class MorePage extends StatelessWidget {
  const MorePage({super.key, required this.title, required this.items});

  final String title;
  final List<MoreItem> items;

  Future<void> _logout(BuildContext context) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Keluar dari aplikasi?',
      message: 'Anda perlu masuk kembali untuk memakai aplikasi.',
      confirmLabel: 'Keluar',
      danger: true,
    );
    if (ok && context.mounted) await context.read<AuthProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBars.basic(title),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user != null)
            AppCard(
              child: Row(
                children: [
                  Avatar(name: user.name, size: 54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: AppText.section, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(user.email, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        StatusBadge.text(Status.roleLabel(user.role), Tone.indigo),
                      ],
                    ),
                  ),
                  IconButton(tooltip: 'Ubah profil', onPressed: () => ProfileEditSheet.show(context), icon: const Icon(Icons.edit_outlined)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  ListTile(
                    leading: Icon(items[i].icon, color: AppColors.indigo),
                    title: Text(items[i].label, style: AppText.body),
                    subtitle: items[i].subtitle == null ? null : Text(items[i].subtitle!, style: AppText.caption),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                    onTap: items[i].onTap,
                  ),
                  if (i < items.length - 1) const Divider(height: 1, color: AppColors.border),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppButton(label: 'Keluar', icon: Icons.logout_rounded, kind: AppButtonKind.secondary, onPressed: () => _logout(context)),
          const SizedBox(height: 12),
          const Center(child: Text('Bimbingan Online 1.0.0', style: AppText.caption)),
        ],
      ),
    );
  }
}
