import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/material_model.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/providers/offline_provider.dart';
import 'package:bimbingan_online/services/download_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class MaterialDetailScreen extends StatefulWidget {
  const MaterialDetailScreen({super.key, required this.material, required this.className, required this.canManage});

  final MaterialModel material;
  final String className;
  final bool canManage;

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> {
  bool _busy = false;

  MaterialModel get _m => widget.material;

  /// Siswa: unduh sekali lalu tersimpan offline. Tutor dan admin: unduh sementara lalu buka.
  Future<void> _openFile() async {
    setState(() => _busy = true);
    try {
      final offline = context.read<OfflineProvider>();
      final isSiswa = context.read<AuthProvider>().user?.isSiswa ?? false;
      final saved = offline.find(_m.id);
      if (saved != null) {
        await offline.open(saved);
      } else if (isSiswa) {
        final item = await offline.download(_m, className: widget.className);
        await offline.open(item);
      } else {
        final files = context.read<DownloadService>();
        final path = await files.downloadUrl(_m.fileUrl!);
        await files.open(path);
      }
    } catch (e) {
      if (mounted) Toast.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeOffline() async {
    final offline = context.read<OfflineProvider>();
    final saved = offline.find(_m.id);
    if (saved == null) return;
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus unduhan?',
      message: 'File akan dihapus dari perangkat. Anda tetap dapat mengunduhnya lagi saat online.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (ok) await offline.remove(saved);
  }

  Future<void> _openVideo() async {
    final uri = Uri.tryParse(_m.videoUrl ?? '');
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) Toast.show(context, 'Tautan video tidak dapat dibuka.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final offline = context.watch<OfflineProvider>();
    final saved = offline.find(_m.id);
    final downloading = offline.isDownloading(_m.id);
    final isSiswa = context.watch<AuthProvider>().user?.isSiswa ?? false;

    return Scaffold(
      appBar: AppBars.basic('Detail materi'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_m.meetingNo != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('Pertemuan ${_m.meetingNo}', style: AppText.label.copyWith(color: AppColors.indigo)),
            ),
          Text(_m.title, style: AppText.heading),
          const SizedBox(height: 4),
          Text(widget.className, style: AppText.caption),
          if (_m.description != null && _m.description!.isNotEmpty) ...[
            const SizedBox(height: 16),
            AppCard(child: Text(_m.description!, style: AppText.body)),
          ],
          if (_m.hasFile) ...[
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.insert_drive_file_outlined, color: AppColors.indigo),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_m.fileName ?? 'File materi', style: AppText.label.copyWith(fontSize: 14))),
                    ],
                  ),
                  if (saved != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.download_done_rounded, size: 16, color: AppColors.success),
                        const SizedBox(width: 6),
                        Text('Tersimpan di perangkat, dapat dibuka tanpa internet', style: AppText.caption.copyWith(color: AppColors.success)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  AppButton(
                    label: saved != null ? 'Buka file' : (isSiswa ? 'Unduh dan buka' : 'Buka file'),
                    icon: saved != null ? Icons.open_in_new_rounded : Icons.download_rounded,
                    loading: _busy || downloading,
                    onPressed: _openFile,
                  ),
                  if (saved != null && isSiswa) ...[
                    const SizedBox(height: 8),
                    AppButton(label: 'Hapus unduhan', kind: AppButtonKind.text, onPressed: _removeOffline),
                  ],
                ],
              ),
            ),
          ],
          if (_m.hasVideo) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.play_circle_outline_rounded, color: AppColors.indigo),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_m.videoUrl!, style: AppText.caption, maxLines: 2, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppButton(label: 'Buka video', icon: Icons.play_arrow_rounded, kind: AppButtonKind.secondary, onPressed: _openVideo),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
