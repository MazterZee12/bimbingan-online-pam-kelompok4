import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:flutter/material.dart';

/// Bottom sheet daftar pilihan (pengganti dropdown).
class PickSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<T> items,
    required String Function(T item) labelOf,
    String Function(T item)? subtitleOf,
    T? selected,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Align(alignment: Alignment.centerLeft, child: Text(title, style: AppText.section)),
              ),
              Flexible(
                child: items.isEmpty
                    ? const Padding(padding: EdgeInsets.all(32), child: Text('Tidak ada pilihan tersedia', style: AppText.bodyMuted))
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final item = items[i];
                          return ListTile(
                            title: Text(labelOf(item), style: AppText.body),
                            subtitle: subtitleOf == null ? null : Text(subtitleOf(item), style: AppText.caption),
                            trailing: item == selected ? const Icon(Icons.check_rounded, color: AppColors.indigo) : null,
                            onTap: () => Navigator.pop(ctx, item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
