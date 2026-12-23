import 'package:bimbingan_online/core/utils/json_utils.dart';

class AnnouncementModel {
  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    this.classId,
    this.className,
    this.authorName,
    this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> j) => AnnouncementModel(
        id: Json.intOf(j['id']) ?? 0,
        title: Json.str(j['title']) ?? '',
        body: Json.str(j['body']) ?? '',
        classId: Json.intOf(j['class_id']),
        className: Json.str(Json.map(j['class_room'])?['name']),
        authorName: Json.str(Json.map(j['author'])?['name']),
        createdAt: Json.date(j['created_at']),
      );

  final int id;
  final String title;
  final String body;
  final int? classId;
  final String? className;
  final String? authorName;
  final DateTime? createdAt;

  bool get isGeneral => classId == null;
  String get scopeLabel => isGeneral ? 'Umum' : (className ?? 'Kelas');
}
