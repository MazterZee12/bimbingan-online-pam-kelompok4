import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/material_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/offline_provider.dart';
import 'package:bimbingan_online/screens/shared/material_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/material_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F06 (tutor kelola materi) dan F07 (siswa melihat materi dan status offline).
class MaterialsTab extends StatefulWidget {
  const MaterialsTab({super.key, required this.classId, required this.className, required this.canManage});

  final int classId;
  final String className;
  final bool canManage;

  @override
  State<MaterialsTab> createState() => _MaterialsTabState();
}

class _MaterialsTabState extends State<MaterialsTab> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<MaterialModel>> _provider =
      AsyncProvider<List<MaterialModel>>(() => _services.materials.list(widget.classId))..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _form({MaterialModel? existing}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => MaterialFormScreen(classId: widget.classId, existing: existing)),
    );
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _open(MaterialModel m) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => MaterialDetailScreen(material: m, className: widget.className, canManage: widget.canManage)),
    );
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _delete(MaterialModel m) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus materi?',
      message: '"${m.title}" akan dihapus beserta filenya.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (!ok) return;
    try {
      await _services.materials.delete(m.id);
      _provider.load(silent: true);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final offline = context.watch<OfflineProvider>();
    return Column(
      children: [
        if (widget.canManage)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: AppButton(label: 'Tambah materi', icon: Icons.add_rounded, kind: AppButtonKind.secondary, onPressed: () => _form()),
          ),
        Expanded(
          child: AsyncView<List<MaterialModel>>(
            provider: _provider,
            isEmpty: (items) => items.isEmpty,
            emptyIcon: Icons.menu_book_outlined,
            emptyTitle: 'Belum ada materi',
            emptyMessage: widget.canManage ? 'Tambahkan materi PDF, gambar, atau tautan video untuk kelas ini.' : 'Tutor belum mengunggah materi.',
            builder: (context, items) => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final m = items[i];
                final saved = offline.find(m.id) != null;
                return AppCard(
                  onTap: () => _open(m),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          m.meetingNo != null ? 'P${m.meetingNo}' : 'M',
                          style: AppText.label.copyWith(color: AppColors.indigo, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.title, style: AppText.label.copyWith(fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                            if (m.description != null && m.description!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(m.description!, style: AppText.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                if (m.hasFile) _Chip(icon: Icons.attach_file_rounded, text: m.fileName ?? 'File'),
                                if (m.hasVideo) const _Chip(icon: Icons.play_circle_outline_rounded, text: 'Video'),
                                if (saved) const _Chip(icon: Icons.download_done_rounded, text: 'Tersimpan offline', color: AppColors.success),
                                Text(Fmt.date(m.createdAt), style: AppText.caption),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (widget.canManage)
                        PopupMenuButton<String>(
                          onSelected: (v) => v == 'edit' ? _form(existing: m) : _delete(m),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Ubah')),
                            PopupMenuItem(value: 'delete', child: Text('Hapus')),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text, this.color = AppColors.textSecondary});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 150),
          child: Text(text, style: AppText.caption.copyWith(color: color), maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
