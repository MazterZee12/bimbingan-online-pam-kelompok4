import 'package:bimbingan_online/models/offline_material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// F07: metadata materi yang diunduh disimpan di SQLite agar daftar offline bisa dibuka tanpa internet.
class OfflineDb {
  Database? _db;

  Future<Database> _open() async {
    final existing = _db;
    if (existing != null) return existing;
    final path = p.join(await getDatabasesPath(), 'bimbingan_online.db');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE downloaded_materials (
          material_id INTEGER NOT NULL,
          user_id INTEGER NOT NULL,
          class_id INTEGER NOT NULL,
          class_name TEXT,
          title TEXT NOT NULL,
          file_name TEXT NOT NULL,
          local_path TEXT NOT NULL,
          downloaded_at INTEGER NOT NULL,
          PRIMARY KEY (material_id, user_id)
        )
      '''),
    );
    return _db = db;
  }

  Future<List<OfflineMaterial>> list(int userId) async {
    final db = await _open();
    final rows = await db.query('downloaded_materials', where: 'user_id = ?', whereArgs: [userId], orderBy: 'downloaded_at DESC');
    return rows.map(OfflineMaterial.fromRow).toList();
  }

  Future<void> save(OfflineMaterial item) async {
    final db = await _open();
    await db.insert('downloaded_materials', item.toRow(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(int materialId, int userId) async {
    final db = await _open();
    await db.delete('downloaded_materials', where: 'material_id = ? AND user_id = ?', whereArgs: [materialId, userId]);
  }
}
