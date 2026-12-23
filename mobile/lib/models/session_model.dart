import 'package:bimbingan_online/core/utils/json_utils.dart';

class SessionModel {
  const SessionModel({
    required this.id,
    required this.classId,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    this.description,
    this.meetLink,
    this.googleEventId,
    this.className,
  });

  factory SessionModel.fromJson(Map<String, dynamic> j) => SessionModel(
        id: Json.intOf(j['id']) ?? 0,
        classId: Json.intOf(j['class_id']) ?? 0,
        title: Json.str(j['title']) ?? '',
        startsAt: Json.date(j['starts_at']) ?? DateTime.now(),
        endsAt: Json.date(j['ends_at']) ?? DateTime.now(),
        description: Json.str(j['description']),
        meetLink: Json.str(j['meet_link']),
        googleEventId: Json.str(j['google_event_id']),
        className: Json.str(Json.map(j['class_room'])?['name']),
      );

  final int id;
  final int classId;
  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String? description;
  final String? meetLink;
  final String? googleEventId;
  final String? className;

  bool get isOver => DateTime.now().isAfter(endsAt);
  bool get isLive => !isOver && DateTime.now().isAfter(startsAt);
  bool get hasMeet => meetLink != null && meetLink!.isNotEmpty;
}
