import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/offline_material.dart';
import 'package:bimbingan_online/providers/offline_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F07: daftar materi yang tersimpan di perangkat. Halaman ini bekerja tanpa internet.
class OfflineMaterialsScreen extends StatelessWidget {
  const OfflineMaterialsScreen({super.key});

  Future<void> _open(BuildContext context, OfflineMaterial item) async {
    try {
      await context.read<OfflineProvider>().open(item);
    } catch (e) {
      if (context.mounted) Toast.error(context, e);
    }
  }

  Future<void> _remove(BuildContext context, OfflineMaterial item) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus unduhan?',
      message: '"${item.title}" akan dihapus dari perangkat.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (ok && context.mounted) await context.read<OfflineProvider>().remove(item);
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<OfflineProvider>().items;
    return Scaffold(
      appBar: AppBars.basic('Materi offline'),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.offline_pin_outlined,
              title: 'Belum ada materi offline',
              message: 'Buka sebuah materi lalu pilih Unduh dan buka. Materi yang diunduh dapat dibaca tanpa internet.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                if (i == 0) {
                  return DecoratedBox(
                    decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(12)),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.download_done_rounded, size: 18, color: AppColors.success),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Materi di bawah tersimpan di perangkat dan dapat dibuka tanpa internet.',
                              style: TextStyle(fontFamily: AppText.family, fontSize: 12, height: 1.5, color: AppColors.success),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final item = items[i - 1];
                return AppCard(
                  onTap: () => _open(context, item),
                  child: Row(
                    children: [
                      const Icon(Icons.insert_drive_file_outlined, color: AppColors.indigo),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title, style: AppText.label.copyWith(fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                            Text('${item.className ?? 'Kelas'} • ${Fmt.date(item.downloadedAt)}', style: AppText.caption),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus unduhan',
                        onPressed: () => _remove(context, item),
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
