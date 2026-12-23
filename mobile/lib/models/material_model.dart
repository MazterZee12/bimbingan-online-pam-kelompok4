import 'package:bimbingan_online/core/utils/json_utils.dart';

class MaterialModel {
  const MaterialModel({
    required this.id,
    required this.classId,
    required this.title,
    this.description,
    this.meetingNo,
    this.fileName,
    this.fileUrl,
    this.videoUrl,
    this.createdAt,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> j) => MaterialModel(
        id: Json.intOf(j['id']) ?? 0,
        classId: Json.intOf(j['class_id']) ?? 0,
        title: Json.str(j['title']) ?? '',
        description: Json.str(j['description']),
        meetingNo: Json.intOf(j['meeting_no']),
        fileName: Json.str(j['file_name']),
        fileUrl: Json.str(j['file_url']),
        videoUrl: Json.str(j['video_url']),
        createdAt: Json.date(j['created_at']),
      );

  final int id;
  final int classId;
  final String title;
  final String? description;
  final int? meetingNo;
  final String? fileName;
  final String? fileUrl;
  final String? videoUrl;
  final DateTime? createdAt;

  bool get hasFile => fileUrl != null;
  bool get hasVideo => videoUrl != null && videoUrl!.isNotEmpty;
}
