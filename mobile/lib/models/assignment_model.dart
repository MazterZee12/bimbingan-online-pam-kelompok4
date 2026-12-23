import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/submission_model.dart';

class AssignmentModel {
  const AssignmentModel({
    required this.id,
    required this.classId,
    required this.title,
    required this.weight,
    this.instruction,
    this.attachmentName,
    this.attachmentUrl,
    this.deadline,
    this.submissionsCount = 0,
    this.gradedCount = 0,
    this.mySubmission,
    this.className,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> j, {String? className}) {
    final mine = Json.map(j['my_submission']);
    return AssignmentModel(
      id: Json.intOf(j['id']) ?? 0,
      classId: Json.intOf(j['class_id']) ?? 0,
      title: Json.str(j['title']) ?? '',
      weight: Json.doubleOf(j['weight']) ?? 0,
      instruction: Json.str(j['instruction']),
      attachmentName: Json.str(j['attachment_name']),
      attachmentUrl: Json.str(j['attachment_url']),
      deadline: Json.date(j['deadline']),
      submissionsCount: Json.intOf(j['submissions_count']) ?? 0,
      gradedCount: Json.intOf(j['graded_count']) ?? 0,
      mySubmission: mine == null ? null : SubmissionModel.fromJson(mine),
      className: className ?? Json.str(Json.map(j['class_room'])?['name']),
    );
  }

  final int id;
  final int classId;
  final String title;
  final double weight;
  final String? instruction;
  final String? attachmentName;
  final String? attachmentUrl;
  final DateTime? deadline;
  final int submissionsCount;
  final int gradedCount;
  final SubmissionModel? mySubmission;
  final String? className;

  bool get isOverdue => deadline != null && DateTime.now().isAfter(deadline!);
  int get pendingGrading => submissionsCount - gradedCount;
}
