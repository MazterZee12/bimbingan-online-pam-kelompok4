import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/services/download_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Pratinjau bukti transfer yang dilindungi token (gambar langsung tampil, PDF dibuka dengan aplikasi lain).
class ProofViewer extends StatefulWidget {
  const ProofViewer({super.key, required this.url});

  final String url;

  @override
  State<ProofViewer> createState() => _ProofViewerState();
}

class _ProofViewerState extends State<ProofViewer> {
  late Future<DownloadedFile> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<ApiClient>().download(widget.url);
  }

  void _retry() => setState(() => _future = context.read<ApiClient>().download(widget.url));

  Future<void> _openPdf(DownloadedFile file) async {
    final service = context.read<DownloadService>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await service.saveBytes(file.fileName, file.bytes);
      await service.open(path);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DownloadedFile>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Skeleton(height: 220, radius: 12);
        }
        final file = snapshot.data;
        if (snapshot.hasError || file == null) {
          return AppCard(
            child: Row(
              children: [
                const Icon(Icons.broken_image_outlined, color: AppColors.textSecondary),
                const SizedBox(width: 12),
                const Expanded(child: Text('Bukti transfer gagal dimuat', style: AppText.bodyMuted)),
                TextButton(onPressed: _retry, child: const Text('Muat ulang')),
              ],
            ),
          );
        }
        final isPdf = (file.contentType ?? '').contains('pdf');
        if (isPdf) {
          return AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_outlined, color: AppColors.error),
                    const SizedBox(width: 12),
                    Expanded(child: Text(file.fileName, style: AppText.body, overflow: TextOverflow.ellipsis)),
                  ],
                ),
                const SizedBox(height: 12),
                AppButton(label: 'Buka PDF', icon: Icons.open_in_new_rounded, kind: AppButtonKind.secondary, onPressed: () => _openPdf(file)),
              ],
            ),
          );
        }
        return GestureDetector(
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => Dialog(
              insetPadding: const EdgeInsets.all(8),
              child: InteractiveViewer(child: Image.memory(file.bytes)),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(file.bytes, fit: BoxFit.cover, height: 240, width: double.infinity),
          ),
        );
      },
    );
  }
}
