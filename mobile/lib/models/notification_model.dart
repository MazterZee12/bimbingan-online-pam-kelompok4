import 'package:bimbingan_online/core/utils/json_utils.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    this.body,
    this.data = const {},
    this.readAt,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) => NotificationModel(
        id: Json.intOf(j['id']) ?? 0,
        type: Json.str(j['type']) ?? 'info',
        title: Json.str(j['title']) ?? '',
        body: Json.str(j['body']),
        data: Json.map(j['data']) ?? const {},
        readAt: Json.date(j['read_at']),
        createdAt: Json.date(j['created_at']),
      );

  final int id;
  final String type;
  final String title;
  final String? body;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime? createdAt;

  bool get isRead => readAt != null;
}
