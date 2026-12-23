import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/widgets/file_pick.dart';
import 'package:flutter/material.dart';

/// Kolom pilih file: menampilkan nama file terpilih, tombol pilih, dan tombol hapus.
class FileField extends StatelessWidget {
  const FileField({
    super.key,
    required this.label,
    required this.file,
    required this.onPick,
    this.onClear,
    this.hint = 'Belum ada file dipilih',
    this.existingName,
  });

  final String label;
  final LocalFile? file;
  final VoidCallback onPick;
  final VoidCallback? onClear;
  final String hint;
  final String? existingName;

  @override
  Widget build(BuildContext context) {
    final text = file?.name ?? (existingName != null ? 'Saat ini: $existingName' : hint);
    final has = file != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPick,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: has ? AppColors.indigo : AppColors.border),
            ),
            child: Row(
              children: [
                Icon(has ? Icons.insert_drive_file_outlined : Icons.upload_file_outlined, size: 22, color: has ? AppColors.indigo : AppColors.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: has ? AppText.body : AppText.bodyMuted,
                  ),
                ),
                if (has && onClear != null)
                  IconButton(visualDensity: VisualDensity.compact, onPressed: onClear, icon: const Icon(Icons.close_rounded, size: 20))
                else
                  const Text('Pilih', style: TextStyle(fontFamily: AppText.family, fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.indigo)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
