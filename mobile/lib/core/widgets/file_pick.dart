import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class LocalFile {
  const LocalFile(this.name, this.path);
  final String name;
  final String path;
}

class FilePick {
  static Future<LocalFile?> document({
    List<String> extensions = const ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'jpg', 'jpeg', 'png', 'zip'],
  }) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: extensions);
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    final path = file.path;
    if (path == null) return null;
    return LocalFile(file.name, path);
  }

  static Future<LocalFile?> _image(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 85, maxWidth: 1800);
    return picked == null ? null : LocalFile(picked.name, picked.path);
  }

  /// Pilih bukti transfer dari kamera, galeri, atau berkas.
  static Future<LocalFile?> chooseProof(BuildContext context) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Align(alignment: Alignment.centerLeft, child: Text('Unggah bukti transfer', style: AppText.section)),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppColors.indigo),
              title: const Text('Ambil foto', style: AppText.body),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.indigo),
              title: const Text('Pilih dari galeri', style: AppText.body),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.attach_file_rounded, color: AppColors.indigo),
              title: const Text('Pilih berkas (PDF atau gambar)', style: AppText.body),
              onTap: () => Navigator.pop(ctx, 'file'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    switch (choice) {
      case 'camera':
        return _image(ImageSource.camera);
      case 'gallery':
        return _image(ImageSource.gallery);
      case 'file':
        return document(extensions: const ['pdf', 'jpg', 'jpeg', 'png']);
      default:
        return null;
    }
  }
}
