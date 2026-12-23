import 'package:bimbingan_online/core/utils/json_utils.dart';

class RecapItem {
  const RecapItem({
    required this.assignmentId,
    required this.title,
    required this.weight,
    required this.submitted,
    required this.isLate,
    this.score,
    this.feedback,
  });

  factory RecapItem.fromJson(Map<String, dynamic> j) => RecapItem(
        assignmentId: Json.intOf(j['assignment_id']) ?? 0,
        title: Json.str(j['title']) ?? '',
        weight: Json.doubleOf(j['weight']) ?? 0,
        submitted: Json.boolOf(j['submitted']),
        isLate: Json.boolOf(j['is_late']),
        score: Json.doubleOf(j['score']),
        feedback: Json.str(j['feedback']),
      );

  final int assignmentId;
  final String title;
  final double weight;
  final bool submitted;
  final bool isLate;
  final double? score;
  final String? feedback;
}

class RecapSummary {
  const RecapSummary({this.average, this.finalScore, this.graded = 0, this.total = 0});

  factory RecapSummary.fromJson(Map<String, dynamic>? j) => RecapSummary(
        average: Json.doubleOf(j?['average']),
        finalScore: Json.doubleOf(j?['final']),
        graded: Json.intOf(j?['graded']) ?? 0,
        total: Json.intOf(j?['total']) ?? 0,
      );

  final double? average;
  final double? finalScore;
  final int graded;
  final int total;
}

class StudentRecap {
  const StudentRecap({
    required this.studentId,
    required this.name,
    required this.email,
    required this.items,
    required this.summary,
  });

  factory StudentRecap.fromJson(Map<String, dynamic> j) {
    final student = Json.map(j['student']);
    return StudentRecap(
      studentId: Json.intOf(student?['id']) ?? 0,
      name: Json.str(student?['name']) ?? '',
      email: Json.str(student?['email']) ?? '',
      items: Json.list(j['items']).map(RecapItem.fromJson).toList(),
      summary: RecapSummary.fromJson(Json.map(j['summary'])),
    );
  }

  final int studentId;
  final String name;
  final String email;
  final List<RecapItem> items;
  final RecapSummary summary;
}

class ClassRecap {
  const ClassRecap({required this.classId, required this.className, required this.students});

  factory ClassRecap.fromJson(Map<String, dynamic> j) {
    final cls = Json.map(j['class']);
    return ClassRecap(
      classId: Json.intOf(cls?['id']) ?? 0,
      className: Json.str(cls?['name']) ?? '',
      students: Json.list(j['students']).map(StudentRecap.fromJson).toList(),
    );
  }

  final int classId;
  final String className;
  final List<StudentRecap> students;
}

/// Baris GET /recap (ringkasan nilai akhir siswa di semua kelas).
class ClassGradeSummary {
  const ClassGradeSummary({required this.classId, required this.className, required this.subject, required this.summary});

  factory ClassGradeSummary.fromJson(Map<String, dynamic> j) => ClassGradeSummary(
        classId: Json.intOf(j['class_id']) ?? 0,
        className: Json.str(j['class_name']) ?? '',
        subject: Json.str(j['subject']) ?? '',
        summary: RecapSummary.fromJson(Json.map(j['summary'])),
      );

  final int classId;
  final String className;
  final String subject;
  final RecapSummary summary;
}
