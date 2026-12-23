import 'package:bimbingan_online/models/material_model.dart';
import 'package:bimbingan_online/models/offline_material.dart';
import 'package:bimbingan_online/services/download_service.dart';
import 'package:bimbingan_online/services/offline_db.dart';
import 'package:flutter/foundation.dart';

/// F07: daftar materi yang sudah diunduh (SQLite) dan proses unduhnya.
class OfflineProvider extends ChangeNotifier {
  OfflineProvider(this._db, this._files);

  final OfflineDb _db;
  final DownloadService _files;

  List<OfflineMaterial> items = const [];
  final Set<int> _downloading = {};
  int? _userId;

  Future<void> load(int userId) async {
    _userId = userId;
    items = await _db.list(userId);
    notifyListeners();
  }

  void reset() {
    items = const [];
    _userId = null;
    notifyListeners();
  }

  OfflineMaterial? find(int materialId) {
    for (final item in items) {
      if (item.materialId == materialId) return item;
    }
    return null;
  }

  bool isDownloading(int materialId) => _downloading.contains(materialId);

  Future<OfflineMaterial> download(MaterialModel material, {String? className}) async {
    final userId = _userId;
    if (userId == null) throw StateError('Sesi belum dimulai');
    _downloading.add(material.id);
    notifyListeners();
    try {
      final path = await _files.downloadMaterial(material, userId);
      final item = OfflineMaterial(
        materialId: material.id,
        userId: userId,
        classId: material.classId,
        className: className,
        title: material.title,
        fileName: material.fileName ?? 'materi',
        localPath: path,
        downloadedAt: DateTime.now(),
      );
      await _db.save(item);
      items = await _db.list(userId);
      return item;
    } finally {
      _downloading.remove(material.id);
      notifyListeners();
    }
  }

  Future<void> remove(OfflineMaterial item) async {
    await _files.delete(item.localPath);
    await _db.delete(item.materialId, item.userId);
    items = await _db.list(item.userId);
    notifyListeners();
  }

  Future<void> open(OfflineMaterial item) async {
    if (!await _files.exists(item.localPath)) {
      await remove(item);
      throw StateError('File tidak ditemukan di perangkat. Unduh ulang materi ini.');
    }
    await _files.open(item.localPath);
  }
}
