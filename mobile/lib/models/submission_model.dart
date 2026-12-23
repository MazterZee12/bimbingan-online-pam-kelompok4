import 'package:bimbingan_online/core/utils/json_utils.dart';

class GradeModel {
  const GradeModel({required this.score, this.feedback, this.gradedAt});

  factory GradeModel.fromJson(Map<String, dynamic> j) => GradeModel(
        score: Json.doubleOf(j['score']) ?? 0,
        feedback: Json.str(j['feedback']),
        gradedAt: Json.date(j['graded_at']),
      );

  final double score;
  final String? feedback;
  final DateTime? gradedAt;
}

class SubmissionModel {
  const SubmissionModel({
    required this.id,
    required this.assignmentId,
    required this.userId,
    required this.fileName,
    required this.fileUrl,
    required this.isLate,
    this.note,
    this.submittedAt,
    this.grade,
    this.studentName,
    this.studentEmail,
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> j) {
    final grade = Json.map(j['grade']);
    final user = Json.map(j['user']);
    return SubmissionModel(
      id: Json.intOf(j['id']) ?? 0,
      assignmentId: Json.intOf(j['assignment_id']) ?? 0,
      userId: Json.intOf(j['user_id']) ?? 0,
      fileName: Json.str(j['file_name']) ?? '',
      fileUrl: Json.str(j['file_url']) ?? '',
      isLate: Json.boolOf(j['is_late']),
      note: Json.str(j['note']),
      submittedAt: Json.date(j['submitted_at']),
      grade: grade == null ? null : GradeModel.fromJson(grade),
      studentName: Json.str(user?['name']),
      studentEmail: Json.str(user?['email']),
    );
  }

  final int id;
  final int assignmentId;
  final int userId;
  final String fileName;
  final String fileUrl;
  final bool isLate;
  final String? note;
  final DateTime? submittedAt;
  final GradeModel? grade;
  final String? studentName;
  final String? studentEmail;
}

/// Hasil GET /assignments/{id}/submissions untuk tutor.
class SubmissionBoard {
  const SubmissionBoard({required this.submissions, required this.notSubmitted});

  factory SubmissionBoard.fromJson(Map<String, dynamic> j) => SubmissionBoard(
        submissions: Json.list(j['submissions']).map(SubmissionModel.fromJson).toList(),
        notSubmitted: Json.list(j['not_submitted']),
      );

  final List<SubmissionModel> submissions;
  final List<Map<String, dynamic>> notSubmitted;
}
