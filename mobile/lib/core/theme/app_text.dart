import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Hierarki tipografi Poppins: Heading, Section Title, Body, Caption, Button, Label.
class AppText {
  static const String family = 'Poppins';

  static const heading = TextStyle(fontFamily: family, fontSize: 22, fontWeight: FontWeight.w600, height: 1.3, color: AppColors.textPrimary);
  static const title = TextStyle(fontFamily: family, fontSize: 18, fontWeight: FontWeight.w600, height: 1.35, color: AppColors.textPrimary);
  static const section = TextStyle(fontFamily: family, fontSize: 16, fontWeight: FontWeight.w600, height: 1.4, color: AppColors.textPrimary);
  static const body = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.textPrimary);
  static const bodyMuted = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.textSecondary);
  static const caption = TextStyle(fontFamily: family, fontSize: 12, fontWeight: FontWeight.w400, height: 1.4, color: AppColors.textSecondary);
  static const label = TextStyle(fontFamily: family, fontSize: 12, fontWeight: FontWeight.w500, height: 1.4, color: AppColors.textPrimary);
  static const button = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w600, height: 1.2);
  static const stat = TextStyle(fontFamily: family, fontSize: 24, fontWeight: FontWeight.w600, height: 1.2, color: AppColors.textPrimary);
}
