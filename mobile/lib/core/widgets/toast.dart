import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/errors.dart';
import 'package:flutter/material.dart';

class Toast {
  static void show(BuildContext context, String message) => _show(context, message, AppColors.textPrimary);

  static void error(BuildContext context, Object error) => _show(context, Errors.text(error), AppColors.error);

  static void _show(BuildContext context, String message, Color background) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Text(message, style: AppText.body.copyWith(color: Colors.white)),
        ),
      );
  }
}
