import 'package:bimbingan_online/core/utils/json_utils.dart';

class ClassModel {
  const ClassModel({
    required this.id,
    required this.name,
    required this.subject,
    required this.level,
    this.description,
    this.tutorId,
    this.tutorName,
    this.schedule,
    this.quota = 0,
    this.fee = 0,
    this.isActive = true,
    this.seatsTaken = 0,
    this.seatsLeft = 0,
    this.myEnrollmentId,
    this.myEnrollmentStatus,
  });

  factory ClassModel.fromJson(Map<String, dynamic> j) {
    final tutor = Json.map(j['tutor']);
    final quota = Json.intOf(j['quota']) ?? 0;
    final taken = Json.intOf(j['seats_taken']) ?? 0;
    return ClassModel(
      id: Json.intOf(j['id']) ?? 0,
      name: Json.str(j['name']) ?? '',
      subject: Json.str(j['subject']) ?? '',
      level: Json.str(j['level']) ?? '',
      description: Json.str(j['description']),
      tutorId: Json.intOf(j['tutor_id']),
      tutorName: Json.str(tutor?['name']),
      schedule: Json.str(j['schedule']),
      quota: quota,
      fee: Json.doubleOf(j['fee']) ?? 0,
      isActive: Json.boolOf(j['is_active'], true),
      seatsTaken: taken,
      seatsLeft: Json.intOf(j['seats_left']) ?? (quota - taken),
      myEnrollmentId: Json.intOf(j['my_enrollment_id']),
      myEnrollmentStatus: Json.str(j['my_enrollment_status']),
    );
  }

  final int id;
  final String name;
  final String subject;
  final String level;
  final String? description;
  final int? tutorId;
  final String? tutorName;
  final String? schedule;
  final int quota;
  final double fee;
  final bool isActive;
  final int seatsTaken;
  final int seatsLeft;
  final int? myEnrollmentId;
  final String? myEnrollmentStatus;

  bool get isFull => seatsLeft <= 0;
  bool get joined => myEnrollmentStatus == 'aktif';
}
