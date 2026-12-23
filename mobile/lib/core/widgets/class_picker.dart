import 'package:bimbingan_online/core/widgets/pick_sheet.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';

class ClassPicker {
  /// Memuat kelas milik pengguna lalu menampilkan pilihan. Mengembalikan null bila dibatalkan atau gagal.
  static Future<ClassModel?> pick(BuildContext context, AppServices services, {String title = 'Pilih kelas'}) async {
    try {
      final classes = await services.classes.list();
      if (!context.mounted) return null;
      return await PickSheet.show<ClassModel>(
        context,
        title: title,
        items: classes,
        labelOf: (c) => c.name,
        subtitleOf: (c) => '${c.subject} • ${c.level}',
      );
    } catch (e) {
      if (context.mounted) Toast.error(context, e);
      return null;
    }
  }
}
