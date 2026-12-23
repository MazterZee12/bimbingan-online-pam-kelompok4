class OfflineMaterial {
  const OfflineMaterial({
    required this.materialId,
    required this.userId,
    required this.classId,
    required this.title,
    required this.fileName,
    required this.localPath,
    required this.downloadedAt,
    this.className,
  });

  factory OfflineMaterial.fromRow(Map<String, Object?> r) => OfflineMaterial(
        materialId: r['material_id'] as int,
        userId: r['user_id'] as int,
        classId: r['class_id'] as int,
        className: r['class_name'] as String?,
        title: r['title'] as String,
        fileName: r['file_name'] as String,
        localPath: r['local_path'] as String,
        downloadedAt: DateTime.fromMillisecondsSinceEpoch(r['downloaded_at'] as int),
      );

  final int materialId;
  final int userId;
  final int classId;
  final String? className;
  final String title;
  final String fileName;
  final String localPath;
  final DateTime downloadedAt;

  Map<String, Object?> toRow() => {
        'material_id': materialId,
        'user_id': userId,
        'class_id': classId,
        'class_name': className,
        'title': title,
        'file_name': fileName,
        'local_path': localPath,
        'downloaded_at': downloadedAt.millisecondsSinceEpoch,
      };
}
