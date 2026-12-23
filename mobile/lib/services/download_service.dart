import 'dart:io';

import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/network/api_exception.dart';
import 'package:bimbingan_online/models/material_model.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Membaca dan menulis file di penyimpanan perangkat (materi offline, PDF rekap, lampiran).
class DownloadService {
  DownloadService(this._api);
  final ApiClient _api;

  Future<Directory> _folder(String name) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, name));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String _safe(String name) => name.replaceAll(RegExp(r'[^A-Za-z0-9._ ]'), '_');

  /// Unduh file materi ke folder privat aplikasi dan kembalikan path lokalnya.
  Future<String> downloadMaterial(MaterialModel material, int userId) async {
    final file = await _api.download(material.fileUrl!);
    final dir = await _folder('materials/$userId');
    final path = p.join(dir.path, '${material.id}_${_safe(material.fileName ?? file.fileName)}');
    await File(path).writeAsBytes(file.bytes, flush: true);
    return path;
  }

  /// Unduh file dari URL API (lampiran tugas, jawaban) ke folder unduhan.
  Future<String> downloadUrl(String url) async {
    final file = await _api.download(url);
    return saveBytes(file.fileName, file.bytes);
  }

  Future<String> saveBytes(String fileName, List<int> bytes) async {
    final dir = await _folder('downloads');
    final path = p.join(dir.path, _safe(fileName));
    await File(path).writeAsBytes(bytes, flush: true);
    return path;
  }

  Future<void> open(String path) async {
    final result = await OpenFilex.open(path);
    if (result.type != ResultType.done) {
      throw const ApiException('Tidak ada aplikasi yang dapat membuka file ini.');
    }
  }

  Future<bool> exists(String path) => File(path).exists();

  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
