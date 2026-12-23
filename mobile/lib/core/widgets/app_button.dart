import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum AppButtonKind { primary, secondary, danger, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AppButtonKind.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final onTap = loading ? null : onPressed;
    final light = kind == AppButtonKind.primary || kind == AppButtonKind.danger;
    final content = loading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: light ? Colors.white : AppColors.indigo),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final Widget button = switch (kind) {
      AppButtonKind.primary => FilledButton(onPressed: onTap, child: content),
      AppButtonKind.danger => FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          child: content,
        ),
      AppButtonKind.secondary => OutlinedButton(onPressed: onTap, child: content),
      AppButtonKind.text => TextButton(onPressed: onTap, child: content),
    };
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
